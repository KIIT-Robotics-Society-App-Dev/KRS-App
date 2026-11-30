import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../models/notice_model.dart';

abstract interface class NoticeRemoteDataSource {
  Future<NoticePageModel> fetchNotices({required int page, required int limit});

  Future<NoticeModel> uploadNotice({
    required String title,
    required String description,
    String? attachmentLink,
  });

  Future<NoticeModel> editNotice({
    required String id,
    required String title,
    required String description,
    String? attachmentLink,
  });

  Future<void> deleteNotice(String id);
}

class NoticeRemoteDataSourceImpl implements NoticeRemoteDataSource {
  NoticeRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<NoticePageModel> fetchNotices({
    required int page,
    required int limit,
  }) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.noticeView,
      queryParameters: {'page': page, 'limit': limit},
    );
    final data = response.data;
    if (data is Map) {
      return NoticePageModel.fromJson(Map<String, dynamic>.from(data));
    }
    throw const SerializationException('Invalid notice page payload.');
  }

  @override
  Future<NoticeModel> uploadNotice({
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiEndpoints.noticeUpload,
      data: {
        'title': title,
        'description': description,
        if (attachmentLink != null && attachmentLink.isNotEmpty)
          'attachmentLink': attachmentLink,
      },
    );
    return _extractNotice(response.data);
  }

  @override
  Future<NoticeModel> editNotice({
    required String id,
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    final response = await _dio.patch<dynamic>(
      ApiEndpoints.noticeEdit(id),
      data: {
        'title': title,
        'description': description,
        if (attachmentLink != null && attachmentLink.isNotEmpty)
          'attachmentLink': attachmentLink,
      },
    );
    return _extractNotice(response.data);
  }

  @override
  Future<void> deleteNotice(String id) async {
    await _dio.delete<dynamic>(ApiEndpoints.noticeDelete(id));
  }

  NoticeModel _extractNotice(dynamic data) {
    if (data is Map) {
      final raw = data['notice'] is Map ? data['notice'] as Map : data;
      return NoticeModel.fromJson(Map<String, dynamic>.from(raw));
    }
    throw const SerializationException('Invalid notice payload.');
  }
}
