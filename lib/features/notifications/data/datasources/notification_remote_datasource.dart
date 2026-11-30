import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';

abstract interface class NotificationRemoteDataSource {
  Future<void> sendBroadcastNotification({
    required String title,
    required String body,
  });
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  NotificationRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<void> sendBroadcastNotification({
    required String title,
    required String body,
  }) async {
    await _dio.post<dynamic>(
      ApiEndpoints.sendBroadcast,
      data: {'title': title, 'body': body},
    );
  }
}
