import 'package:equatable/equatable.dart';

/// Domain-level failure representations independent of Flutter and Dio.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'Connection timed out. Please try again.',
  ]);
}

class CancelledFailure extends Failure {
  const CancelledFailure([super.message = 'Request was cancelled.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.statusCode});
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Authentication failed. Please login again.',
  ]) : super(statusCode: 401);
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure([
    super.message = 'You do not have permission to perform this action.',
  ]) : super(statusCode: 403);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Requested resource was not found.'])
    : super(statusCode: 404);
}

class ConflictFailure extends Failure {
  const ConflictFailure([
    super.message = 'Request conflicts with current data.',
  ]) : super(statusCode: 409);
}

class RateLimitFailure extends Failure {
  const RateLimitFailure([
    super.message = 'Too many requests. Please try again shortly.',
  ]) : super(statusCode: 429);
}

class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Server error. Please try again later.',
    int? statusCode,
  ]) : super(statusCode: statusCode ?? 500);
}

class SerializationFailure extends Failure {
  const SerializationFailure([
    super.message = 'Unexpected data format received from server.',
  ]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Failed to read or write local data.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Something went wrong. Please try again.',
  ]);
}
