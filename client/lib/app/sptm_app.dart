import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/app/app_services.dart';
import 'package:sptm_client/app/app_shell.dart';
import 'package:sptm_client/app/startup_screens.dart';
import 'package:sptm_client/app/theme.dart';
import 'package:sptm_client/infrastructure/local_storage/local_storage.dart';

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

class _SptmAppState extends State<SptmApp> {
  AppServices? _opened;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.services == null) {
      unawaited(_open());
    }
  }

  @override
  void dispose() {
    unawaited(_opened?.dispose());
    super.dispose();
  }

  Future<void> _open() async {
    try {
      final services = await widget.openServices();
      if (!mounted) {
        await services.dispose();
        return;
      }
      setState(() => _opened = services);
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
    final services = widget.services ?? _opened;
    final error = _error;
    return MaterialApp(
      title: 'Smart Personal Task Manager',
      theme: buildTheme(),
      // It would cover the button in the top bar.
      debugShowCheckedModeBanner: false,
      home: services != null
          ? AppShell(services: services)
          : error != null
          ? StartupErrorScreen(message: error, onRetry: _retry)
          : const StartupLoadingScreen(),
    );
  }
}
