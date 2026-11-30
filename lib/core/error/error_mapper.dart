import 'package:dio/dio.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Maps low-level exceptions and Dio responses into typed [AppException] and
/// user-safe domain [Failure] instances.
abstract final class ErrorMapper {
  static AppException mapDioException(DioException error) {
    final inner = error.error;
    if (inner is AppException) {
      return inner;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutException(
          'Connection timed out. Please check your internet and try again.',
        );
      case DioExceptionType.connectionError:
        return const NetworkException(
          'No internet connection. Please check your network and try again.',
        );
      case DioExceptionType.cancel:
        return const RequestCancelledException();
      case DioExceptionType.badCertificate:
        return const NetworkException(
          'Secure connection could not be verified.',
        );
      case DioExceptionType.badResponse:
        return mapStatusCode(
          error.response?.statusCode,
          extractServerMessage(error.response?.data),
        );
      case DioExceptionType.unknown:
        if (inner is FormatException) {
          return SerializationException(
            'Invalid data format received from server.',
            inner,
          );
        }
        return const NetworkException(
          'Unable to reach the server. Please check your internet connection.',
        );
    }
  }

  static AppException mapStatusCode(int? statusCode, [String? serverMessage]) {
    final msg = _sanitizeMessage(serverMessage);
    return switch (statusCode) {
      400 => BadRequestException(
        msg ?? 'Invalid request. Please check your input.',
      ),
      401 => UnauthorizedException(
        msg ?? 'Authentication failed. Please login again.',
      ),
      403 => ForbiddenException(
        msg ?? 'You do not have permission to perform this action.',
      ),
      404 => NotFoundException(msg ?? 'Requested resource was not found.'),
      409 => ConflictException(
        msg ?? 'A conflict occurred with existing data.',
      ),
      422 => UnprocessableEntityException(
        msg ?? 'Submitted data could not be processed.',
      ),
      429 => RateLimitException(
        msg ?? 'Too many requests. Please wait a moment and try again.',
      ),
      final code when code != null && code >= 500 => ServerException(
        msg ?? 'Server error. Please try again later.',
        code,
      ),
      _ => ServerException(msg ?? 'Unexpected server response.', statusCode),
    };
  }

  static String? extractServerMessage(dynamic data) {
    if (data is Map) {
      final candidate = data['message'] ?? data['error'];
      if (candidate != null) {
        final text = candidate.toString().trim();
        if (text.isNotEmpty) return text;
      }
    }
    return null;
  }

  static String? _sanitizeMessage(String? message) {
    if (message == null) return null;
    final trimmed = message.trim();
    if (trimmed.isEmpty) return null;
    // Prevent raw HTML error pages or stack traces from reaching UI.
    if (trimmed.startsWith('<!DOCTYPE') ||
        trimmed.startsWith('<html') ||
        trimmed.contains('StackTrace') ||
        trimmed.length > 240) {
      return null;
    }
    return trimmed;
  }

  static Failure toFailure(Object error) {
    if (error is Failure) return error;
    if (error is DioException) {
      return toFailure(mapDioException(error));
    }
    if (error is FormatException || error is TypeError) {
      return const SerializationFailure();
    }
    if (error is AppException) {
      return switch (error) {
        NetworkException(:final message) => NetworkFailure(message),
        TimeoutException(:final message) => TimeoutFailure(message),
        RequestCancelledException(:final message) => CancelledFailure(message),
        BadRequestException(:final message, :final statusCode) ||
        UnprocessableEntityException(
          :final message,
          :final statusCode,
        ) => ValidationFailure(message, statusCode: statusCode),
        UnauthorizedException(:final message) => UnauthorizedFailure(message),
        ForbiddenException(:final message) => ForbiddenFailure(message),
        NotFoundException(:final message) => NotFoundFailure(message),
        ConflictException(:final message) => ConflictFailure(message),
        RateLimitException(:final message) => RateLimitFailure(message),
        ServerException(:final message, :final statusCode) => ServerFailure(
          message,
          statusCode,
        ),
        SerializationException(:final message) => SerializationFailure(message),
        CacheException(:final message) => CacheFailure(message),
        UnknownAppException(:final message) => UnknownFailure(message),
      };
    }
    return const UnknownFailure();
  }
}
