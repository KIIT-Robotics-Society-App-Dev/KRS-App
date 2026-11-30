import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../models/mom_model.dart';

abstract interface class MoMRemoteDataSource {
  Future<List<MoMModel>> fetchMoMs();

  Future<String> uploadMoM({
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  });

  Future<String> editMoM({
    required String id,
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  });

  Future<String> deleteMoM(String id);
}

class MoMRemoteDataSourceImpl implements MoMRemoteDataSource {
  MoMRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<MoMModel>> fetchMoMs() async {
    final response = await _dio.get<dynamic>(ApiEndpoints.momList);
    final data = response.data;
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((item) => MoMModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    throw const SerializationException('Invalid MoM list payload.');
  }

  @override
  Future<String> uploadMoM({
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async {
    final response = await _dio.post<dynamic>(
      ApiEndpoints.momUpload,
      data: {
        'title': title,
        'docLink': docLink,
        'domains': domains,
        'meetType': meetType,
      },
    );
    return _extractMessage(response.data, fallback: 'Upload completed.');
  }

  @override
  Future<String> editMoM({
    required String id,
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async {
    final response = await _dio.put<dynamic>(
      ApiEndpoints.momEdit(id),
      data: {
        'title': title,
        'docLink': docLink,
        'domains': domains,
        'meetType': meetType,
      },
    );
    return _extractMessage(
      response.data,
      fallback: 'MoM updated successfully.',
    );
  }

  @override
  Future<String> deleteMoM(String id) async {
    final response = await _dio.delete<dynamic>(ApiEndpoints.momDelete(id));
    return _extractMessage(response.data, fallback: 'MoM deleted successfully');
  }

  String _extractMessage(dynamic data, {required String fallback}) {
    if (data is Map && data['message'] != null) {
      final msg = data['message'].toString().trim();
      if (msg.isNotEmpty) return msg;
    }
    return fallback;
  }
}
