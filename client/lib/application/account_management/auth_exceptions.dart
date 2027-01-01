/// The fields of the login and registration forms.
enum AuthField { name, email, password }

/// Something that `AuthService` could not do. The local data is not affected.
sealed class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The input is incomplete or malformed, so it was not sent.
class AuthValidationException extends AuthException {
  AuthValidationException(this.errors) : super(errors.values.join(' '));

  final Map<AuthField, String> errors;
}

/// The email address or password is wrong, or Google's token was rejected.
class InvalidCredentialsException extends AuthException {
  const InvalidCredentialsException(super.message);
}

class EmailAlreadyInUseException extends AuthException {
  const EmailAlreadyInUseException()
    : super('There is already an account with this email address. Sign in.');
}

/// Too many attempts with a wrong password.
class AccountLockedException extends AuthException {
  const AccountLockedException()
    : super(
        'This account is locked after too many failed attempts. '
        'Please try again later.',
      );
}

class AuthServerUnreachableException extends AuthException {
  const AuthServerUnreachableException()
    : super(
        'The server cannot be reached. Check your connection, or continue '
        'offline.',
      );
}

class GoogleSignInUnavailableException extends AuthException {
  const GoogleSignInUnavailableException()
    : super(
        'Google sign-in is not set up for this app. '
        'Use your email address and password instead.',
      );
}

/// Any other failure of the server.
class AuthServerException extends AuthException {
  const AuthServerException(super.message);
}

/// The device holds the data of another account, which must not be mixed with
/// that of the new one.
class LocalDataOfOtherAccountException extends AuthException {
  const LocalDataOfOtherAccountException(this.email, this.unsentChangeCount)
    : super('This device holds the data of $email.');

  final String email;

  /// The number of changes that exist only on this device.
  final int unsentChangeCount;
}

class NotSignedInException extends AuthException {
  const NotSignedInException() : super('Sign in to synchronize your data.');
}
