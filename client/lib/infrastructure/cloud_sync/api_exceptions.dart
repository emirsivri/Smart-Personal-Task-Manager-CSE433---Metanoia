/// A request to the Sync Server did not succeed.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The server rejected the credentials or the access token (401).
class ApiUnauthorizedException extends ApiException {
  const ApiUnauthorizedException([super.message = 'Please sign in.']);
}

/// The session cannot be renewed, so the user has to sign in again. The tokens
/// are gone, but the local data is not affected.
class SessionExpiredException extends ApiException {
  const SessionExpiredException()
    : super('Your session has expired. Please sign in again.');
}

/// The server rejected the request itself (any other 4xx). Repeating it does
/// not help.
class ApiErrorException extends ApiException {
  const ApiErrorException(this.statusCode, this.code, super.message);

  final int statusCode;

  /// The `error` of the response, such as `EMAIL_ALREADY_IN_USE`.
  final String code;
}

/// The server failed (5xx) or sent something unreadable.
class ApiServerException extends ApiException {
  const ApiServerException(
    this.statusCode, {
    this.code,
    String message = 'The server has a problem. Please try again later.',
  }) : super(message);

  final int statusCode;

  /// The `error` of the response, if it has one.
  final String? code;
}

/// The server could not be reached in time.
class ApiNetworkException extends ApiException {
  const ApiNetworkException() : super('The server could not be reached.');
}
