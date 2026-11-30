import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only HTTP logger that redacts credentials, tokens, OTPs, and PII.
class SafeLoggingInterceptor extends Interceptor {
  SafeLoggingInterceptor({void Function(String line)? logger})
    : _logger = logger ?? _defaultLogger;

  final void Function(String line) _logger;

  static const Set<String> _sensitiveKeys = {
    'authorization',
    'password',
    'newpassword',
    'token',
    'accesstoken',
    'refreshtoken',
    'idtoken',
    'fcmtoken',
    'otp',
  };

  static void _defaultLogger(String line) {
    if (kDebugMode) {
      debugPrint(line);
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final redactedHeaders = redactValue(options.headers);
      final redactedBody = redactValue(options.data);
      _logger(
        '[HTTP ->] ${options.method} ${options.uri} | '
        'headers: $redactedHeaders | body: $redactedBody',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      _logger(
        '[HTTP <-] ${response.statusCode} ${response.requestOptions.uri}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      _logger(
        '[HTTP !!] ${err.response?.statusCode ?? err.type.name} '
        '${err.requestOptions.uri}',
      );
    }
    handler.next(err);
  }

  static dynamic redactValue(dynamic value) {
    if (value is Map) {
      return value.map((key, entry) {
        final keyLower = key.toString().toLowerCase();
        if (_sensitiveKeys.contains(keyLower)) {
          return MapEntry(key, '***REDACTED***');
        }
        return MapEntry(key, redactValue(entry));
      });
    }
    if (value is List) {
      return value.map(redactValue).toList();
    }
    return value;
  }
}
