import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The libraries that the files in [directory] import or export.
Map<String, Set<String>> _librariesUsedIn(String directory) {
  final reference = RegExp(
    r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  final files = Directory(directory)
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));
  return {
    for (final file in files)
      file.path: {
        for (final match in reference.allMatches(file.readAsStringSync()))
          match.group(1)!,
      },
  };
}

void main() {
  test('only AccountManagement and the composition root use CloudSync', () {
    const allowed = [
      'lib/app/',
      'lib/application/account_management/',
      'lib/infrastructure/cloud_sync/',
    ];
    final used = _librariesUsedIn('lib');

    final users = {
      for (final MapEntry(key: file, value: references) in used.entries)
        if (references.any((reference) => reference.contains('cloud_sync')))
          file.replaceAll(r'\', '/'),
    };

    expect(users, isNotEmpty);
    expect(
      users.where((file) => !allowed.any(file.startsWith)),
      isEmpty,
      reason: 'SDD 3.2',
    );
  });

  test('LoginView only knows AuthService', () {
    final used = _librariesUsedIn('lib/presentation/auth');

    final facades = {
      for (final references in used.values)
        for (final reference in references)
          if (reference.contains('/application/')) reference,
    };

    expect(facades, {
      'package:sptm_client/application/account_management/account_management.dart',
    });
  });

  const forbidden = {
    'lib/presentation': [
      '/infrastructure/',
      'sptm_client/app/',
      'package:drift',
      'package:sqlite3',
      'package:http',
      'package:flutter_secure_storage',
      'package:path_provider',
    ],
    'lib/application': [
      '/presentation/',
      'sptm_client/app/',
      'package:drift',
      'package:sqlite3',
    ],
    'lib/infrastructure': [
      '/application/',
      '/presentation/',
      'sptm_client/app/',
    ],
  };

  for (final MapEntry(key: directory, value: patterns) in forbidden.entries) {
    test('$directory respects the closed layers', () {
      final used = _librariesUsedIn(directory);
      expect(used, isNotEmpty);

      final violations = [
        for (final MapEntry(key: file, value: references) in used.entries)
          for (final reference in references)
            if (patterns.any(reference.contains)) '$file uses $reference',
      ];

      expect(violations, isEmpty);
    });
  }
}
