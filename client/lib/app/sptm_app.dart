import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app_services.dart';
import 'package:sptm_client/app/app_shell.dart';
import 'package:sptm_client/app/startup_screens.dart';
import 'package:sptm_client/app/theme.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';
import 'package:sptm_client/presentation/auth/auth.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// Root widget of the Smart Personal Task Manager client.
class SptmApp extends StatefulWidget {
  const SptmApp({
    super.key,
    this.services,
    this.openServices = AppServices.open,
  });

  /// Ready-made services, for tests. Their creator disposes of them.
  final AppServices? services;

  /// Creates the services if none are given.
  final Future<AppServices> Function() openServices;

  @override
  State<SptmApp> createState() => _SptmAppState();
}

class _SptmAppState extends State<SptmApp> implements AuthChangedListener {
  final _navigator = GlobalKey<NavigatorState>();
  late final AppLifecycleListener _lifecycle;
  AppServices? _services;
  String? _error;

  /// Whether the views with the data are shown instead of the login.
  var _isUnlocked = false;

  /// Counts the synchronizations that have changed the data.
  var _revision = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _sync);
    if (widget.services case final services?) {
      _use(services);
    } else {
      unawaited(_open());
    }
  }

  void _use(AppServices services) {
    _services = services;
    _isUnlocked = services.authService.lifecycleState.isUnlocked;
    services.authService.subscribe(this);
  }

  /// Other devices may have changed something while the app was hidden.
  void _sync() {
    final authService = _services?.authService;
    if (authService != null && authService.isAuthenticated()) {
      unawaited(authService.requestSync());
    }
  }

  @override
  void onAuthChanged() {
    final isUnlocked = _services!.authService.lifecycleState.isUnlocked;
    if (isUnlocked == _isUnlocked) {
      return;
    }
    // Forms and dialogs still belong to the previous session.
    _navigator.currentState?.popUntil((route) => route.isFirst);
    setState(() => _isUnlocked = isUnlocked);
  }

  @override
  void onSyncCompleted(SyncResult result) {
    if (result.receivedCount > 0) {
      setState(() => _revision++);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _services?.authService.unsubscribe(this);
    if (widget.services == null) {
      unawaited(_services?.dispose());
    }
    super.dispose();
  }

  Future<void> _open() async {
    try {
      final services = await widget.openServices();
      if (!mounted) {
        await services.dispose();
        return;
      }
      setState(() => _use(services));
    } on LocalDatabaseUnavailableException catch (error) {
      _showError('${error.message} Your data has not been changed.');
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      _showError('The app could not be started.');
    }
  }

  void _showError(String message) {
    if (mounted) {
      setState(() => _error = message);
    }
  }

  void _retry() {
    setState(() => _error = null);
    unawaited(_open());
  }

  @override
  Widget build(BuildContext context) {
    final services = _services;
    final error = _error;
    return MaterialApp(
      navigatorKey: _navigator,
      title: 'Smart Personal Task Manager',
      theme: buildTheme(),
      // It would cover the button in the top bar.
      debugShowCheckedModeBanner: false,
      // Above the navigator, so that it also reaches open forms.
      builder: (_, child) => RefreshScope(revision: _revision, child: child!),
      home: services != null
          ? _isUnlocked
                ? AppShell(services: services)
                : LoginView(authService: services.authService)
          : error != null
          ? StartupErrorScreen(message: error, onRetry: _retry)
          : const StartupLoadingScreen(),
    );
  }
}
