/// Base class for every error the data layer throws.
class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// No internet, timeout, or the server could not be reached.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No connection. Check your internet and try again.',
  ]);
}

/// The session is invalid and could not be refreshed.
class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Your session has expired. Please sign in again.',
  ]) : super(statusCode: 401);
}

/// Duplicate value or a foreign-key conflict (HTTP 409).
class ConflictException extends AppException {
  const ConflictException(super.message) : super(statusCode: 409);
}

/// Any other failed request (validation errors, server errors).
class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}