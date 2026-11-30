/// Base infrastructure exception thrown by data sources and interceptors.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() =>
      '$runtimeType(statusCode: $statusCode, message: $message)';
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

class TimeoutException extends AppException {
  const TimeoutException([
    super.message = 'Connection timed out. Please try again.',
  ]);
}

class RequestCancelledException extends AppException {
  const RequestCancelledException([super.message = 'Request was cancelled.']);
}

class BadRequestException extends AppException {
  const BadRequestException(super.message, {super.statusCode = 400});
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Session expired. Please login again.',
  ]) : super(statusCode: 401);
}

class ForbiddenException extends AppException {
  const ForbiddenException([
    super.message = 'You do not have permission to perform this action.',
  ]) : super(statusCode: 403);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Requested resource was not found.'])
    : super(statusCode: 404);
}

class ConflictException extends AppException {
  const ConflictException([
    super.message = 'Request conflicts with current state.',
  ]) : super(statusCode: 409);
}

class UnprocessableEntityException extends AppException {
  const UnprocessableEntityException([
    super.message = 'Submitted data could not be processed.',
  ]) : super(statusCode: 422);
}

class RateLimitException extends AppException {
  const RateLimitException([
    super.message = 'Too many requests. Please wait and try again.',
  ]) : super(statusCode: 429);
}

class ServerException extends AppException {
  const ServerException([
    super.message = 'Server error. Please try again later.',
    int? statusCode,
  ]) : super(statusCode: statusCode ?? 500);
}

class SerializationException extends AppException {
  const SerializationException([
    super.message = 'Unable to process server response.',
    Object? cause,
  ]) : super(cause: cause);
}

class CacheException extends AppException {
  const CacheException([
    super.message = 'Unable to access local storage.',
    Object? cause,
  ]) : super(cause: cause);
}

class UnknownAppException extends AppException {
  const UnknownAppException([
    super.message = 'An unexpected error occurred.',
    Object? cause,
  ]) : super(cause: cause);
}
