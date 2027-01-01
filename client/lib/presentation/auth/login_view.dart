import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// Signs in, registers, or lets the user continue without an account (FR-9).
class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.authService});

  final AuthService authService;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _isRegistering = false;
  var _isPasswordVisible = false;
  var _isBusy = false;
  var _fieldErrors = const <AuthField, String>{};
  late String? _error = _expiredSessionMessage;

  String? get _expiredSessionMessage {
    final status = widget.authService.getSyncStatus();
    return status.state == SyncState.sessionExpired ? status.lastError : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() => _run(
    () => _isRegistering
        ? widget.authService.register(_name.text, _email.text, _password.text)
        : widget.authService.logIn(_email.text, _password.text),
  );

  Future<void> _signInWithGoogle() => _run(() async {
    final token = await widget.authService.requestGoogleIdToken();
    if (token != null) {
      await widget.authService.logInWithGoogle(token);
    }
  });

  /// Once the user is signed in, the app replaces this view.
  Future<void> _run(Future<void> Function() action) async {
    if (_isBusy) {
      return;
    }
    setState(() {
      _isBusy = true;
      _error = null;
      _fieldErrors = const {};
    });
    LocalDataOfOtherAccountException? conflict;
    try {
      await action();
    } on AuthValidationException catch (error) {
      _fieldErrors = error.errors;
    } on LocalDataOfOtherAccountException catch (error) {
      conflict = error;
    } on Object catch (error, stackTrace) {
      _error = describeError(error, stackTrace);
    }
    if (!mounted) {
      return;
    }
    setState(() => _isBusy = false);
    if (conflict != null && await _confirmReplacing(conflict) && mounted) {
      await _run(() async {
        await widget.authService.logOut(deleteLocalData: true);
        await action();
      });
    }
  }

  Future<bool> _confirmReplacing(LocalDataOfOtherAccountException conflict) {
    final count = conflict.unsentChangeCount;
    return confirm(
      context,
      title: 'Use another account?',
      message:
          '${conflict.message} It has to be deleted from this device before '
          'you can use another account. '
          '${count == 0 ? 'All of it is also on the server.' : 'This includes $count '
                    '${count == 1 ? 'change that is' : 'changes that are'} '
                    'not on the server yet and will be lost.'}',
      action: 'Delete and continue',
    );
  }

  void _toggleMode() => setState(() {
    _isRegistering = !_isRegistering;
    _error = null;
    _fieldErrors = const {};
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Text(
                      'Smart Personal Task Manager',
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      _isRegistering
                          ? 'Create an account to keep your devices in sync.'
                          : 'Sign in to keep your devices in sync.',
                      textAlign: TextAlign.center,
                    ),
                    if (error != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          style: TextStyle(color: theme.colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    if (_isRegistering)
                      _buildField(
                        AuthField.name,
                        _name,
                        label: 'Name',
                        autofillHint: AutofillHints.name,
                      ),
                    _buildField(
                      AuthField.email,
                      _email,
                      label: 'Email',
                      autofillHint: AutofillHints.email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _buildField(
                      AuthField.password,
                      _password,
                      label: 'Password',
                      autofillHint: _isRegistering
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ),
                    FilledButton(
                      onPressed: _isBusy ? null : _submit,
                      child: Text(
                        _isBusy
                            ? 'Please wait...'
                            : _isRegistering
                            ? 'Create account'
                            : 'Sign in',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _isBusy ? null : _signInWithGoogle,
                      child: const Text('Sign in with Google'),
                    ),
                    TextButton(
                      onPressed: _isBusy ? null : _toggleMode,
                      child: Text(
                        _isRegistering
                            ? 'I already have an account'
                            : 'Create a new account',
                      ),
                    ),
                    const Divider(),
                    TextButton(
                      onPressed: _isBusy
                          ? null
                          : widget.authService.continueOffline,
                      child: const Text('Continue offline'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    AuthField field,
    TextEditingController controller, {
    required String label,
    required String autofillHint,
    TextInputType? keyboardType,
  }) {
    final isPassword = field == AuthField.password;
    return TextField(
      controller: controller,
      enabled: !_isBusy,
      obscureText: isPassword && !_isPasswordVisible,
      autocorrect: false,
      enableSuggestions: !isPassword,
      keyboardType: keyboardType,
      autofillHints: [autofillHint],
      textInputAction: isPassword ? TextInputAction.done : TextInputAction.next,
      onSubmitted: isPassword ? (_) => _submit() : null,
      decoration: InputDecoration(
        labelText: label,
        errorText: _fieldErrors[field],
        errorMaxLines: 3,
        border: const OutlineInputBorder(),
        suffixIcon: isPassword
            ? IconButton(
                onPressed: () =>
                    setState(() => _isPasswordVisible = !_isPasswordVisible),
                tooltip: _isPasswordVisible ? 'Hide password' : 'Show password',
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                ),
              )
            : null,
      ),
    );
  }
}
