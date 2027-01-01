import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:sptm_client/presentation/auth/auth.dart';

import '../support/app_harness.dart';
import '../support/fake_sync_server.dart';
import '../support/in_memory_secure_key_store.dart';
import '../support/records.dart' as records;

void main() {
  late FakeSyncServer server;

  setUp(() => server = FakeSyncServer());

  Future<AppHarness> start(
    WidgetTester tester, {
    Size window = wideWindow,
    Future<void> Function(AppServices services)? prepare,
  }) async => AppHarness.start(
    tester,
    window: window,
    prepare: prepare,
    services: await AppServices.forDatabase(
      LocalDatabase.inMemory(),
      keyStore: InMemorySecureKeyStore(),
      httpClient: server.client,
    ),
  );

  Future<void> signIn(AppHarness app) async {
    await app.enter('Email', 'ada@example.com');
    await app.enter('Password', 'longenough');
    await app.tapText('Sign in');
  }

  for (final window in [wideWindow, const Size(320, 640)]) {
    testWidgets('signs in on a window of $window', (tester) async {
      server.put(
        'inbox_item',
        'i1',
        records.inboxItem('i1').toJson(),
        updatedAt: records.createdAt,
      );
      final app = await start(tester, window: window);
      expect(find.byType(LoginView), findsOneWidget);

      await signIn(app);

      expect(find.byType(LoginView), findsNothing);
      // The first synchronization has already brought the data.
      expect(app.inboxCount(1), findsOneWidget);
      expect(find.textContaining('Synced '), findsOneWidget);
    });
  }

  testWidgets('registers a new account', (tester) async {
    final app = await start(tester);
    await app.tapText('Create a new account');

    await app.tapText('Create account');
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(server.requests, isEmpty);

    await app.enter('Name', 'Ada');
    await app.enter('Email', 'ada@example.com');
    await app.enter('Password', 'longenough');
    await app.tapText('Create account');

    expect(find.text('Task Summary'), findsOneWidget);
    expect(server.paths.first, '/auth/register');
  });

  for (final (name, respond, message)
      in <(String, http.Response Function(), String)>[
        (
          'wrong credentials',
          () => FakeSyncServer.error(
            401,
            'INVALID_CREDENTIALS',
            'The email address or password is wrong',
          ),
          'The email address or password is wrong',
        ),
        (
          'a taken email address',
          () => FakeSyncServer.error(409, 'EMAIL_ALREADY_IN_USE', 'Taken'),
          'already an account',
        ),
        (
          'a locked account',
          () => FakeSyncServer.error(423, 'ACCOUNT_LOCKED', 'Locked'),
          'too many failed attempts',
        ),
        (
          'an unreachable server',
          () => throw const SocketException('offline'),
          'cannot be reached',
        ),
      ]) {
    testWidgets('explains $name', (tester) async {
      server.intercept = (_) => respond();
      final app = await start(tester);

      await signIn(app);

      expect(find.textContaining(message), findsOneWidget);
      // The input stays, so that the user can correct it.
      expect(find.text('ada@example.com'), findsOneWidget);
    });
  }

  testWidgets('explains that Google sign-in is not set up', (tester) async {
    final app = await start(tester);

    await app.tapText('Sign in with Google');

    expect(find.textContaining('Google sign-in is not set up'), findsOneWidget);
  });

  testWidgets('works offline first and takes the data into the account', (
    tester,
  ) async {
    final app = await start(tester);
    await app.tapText('Continue offline');
    expect(find.textContaining('Offline mode'), findsOneWidget);
    expect(find.text('Sync now'), findsNothing);
    await app.gtd.captureInboxItem('Call Sam');
    await app.missions.saveMissionStatement('Live well');

    await app.tap(find.byTooltip('Account'));
    expect(find.text('Working offline'), findsOneWidget);
    await app.tapText('Sign in');
    await signIn(app);

    expect(app.inboxCount(1), findsOneWidget);
    expect(find.text('Live well'), findsOneWidget);
    expect(server.stored.keys.map((key) => key.$1), {
      'inbox_item',
      'mission_statement',
      'mission_statement_version',
    });
    // The facades now work for the account.
    await app.missions.saveMissionStatement('Live better');
    expect(
      (await app.missions.getCurrentMissionStatement())!.id,
      records.ownerId,
    );
  });

  testWidgets('signs out from an open form and keeps the data', (tester) async {
    final app = await start(tester);
    await signIn(app);
    await app.gtd.captureInboxItem('Call Sam');
    await app.newTask();
    expect(find.text('Save Task'), findsOneWidget);

    // The server ends the session while the form is open.
    server
      ..accessToken = 'access-5'
      ..refreshToken = 'revoked';
    await app.services.authService.requestSync();
    await tester.pumpAndSettle();

    expect(find.text('Save Task'), findsNothing);
    expect(find.textContaining('session has expired'), findsOneWidget);
    expect(await app.gtd.getUnprocessedItems(), hasLength(1));
  });

  testWidgets('signs out and deletes the data if the user wants', (
    tester,
  ) async {
    final app = await start(tester);
    await signIn(app);
    await app.gtd.captureInboxItem('Call Sam');
    await tester.pumpAndSettle();

    await app.tap(find.byTooltip('Account'));
    expect(find.textContaining('ada@example.com'), findsOneWidget);
    await app.tapText('Sign out');
    await app.tapText('Cancel');
    expect(find.byType(LoginView), findsNothing);

    await app.tap(find.byTooltip('Account'));
    await app.tapText('Sign out');
    await app.tapText('Also delete local data from this device');
    expect(find.textContaining('1 change'), findsOneWidget);
    await app.tap(find.widgetWithText(FilledButton, 'Sign out'));

    expect(find.byType(LoginView), findsOneWidget);
    expect(await app.gtd.getUnprocessedItems(), isEmpty);
    expect(server.paths.last, '/auth/logout');
  });

  testWidgets('asks before another account replaces the data', (tester) async {
    final app = await start(tester);
    await signIn(app);
    await app.services.authService.logOut();
    await tester.pumpAndSettle();
    server.user = {
      'id': records.otherOwnerId,
      'name': 'Grace',
      'email': 'grace@example.com',
      'authProvider': 'LOCAL',
    };

    await app.enter('Email', 'grace@example.com');
    await app.enter('Password', 'longenough');
    await app.tapText('Sign in');
    expect(find.textContaining('holds the data of ada'), findsOneWidget);
    await app.tapText('Cancel');
    expect(find.byType(LoginView), findsOneWidget);

    await app.tapText('Sign in');
    await app.tapText('Delete and continue');

    expect(find.byType(LoginView), findsNothing);
    expect(app.services.authService.ownerId, records.otherOwnerId);
  });
}
