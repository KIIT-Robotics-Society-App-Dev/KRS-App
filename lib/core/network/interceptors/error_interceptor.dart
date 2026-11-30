import 'package:dio/dio.dart';

import '../../error/error_mapper.dart';

/// Normalizes [DioException] errors into typed [AppException] payloads.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final mapped = ErrorMapper.mapDioException(err);
    handler.next(err.copyWith(error: mapped, message: mapped.message));
  }
}
