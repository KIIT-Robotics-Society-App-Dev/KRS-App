import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../models/managed_member_model.dart';

abstract interface class MemberRemoteDataSource {
  Future<List<ManagedMemberModel>> getPendingMembers();
  Future<List<ManagedMemberModel>> getAllMembers();
  Future<void> updateMemberStatuses(List<Map<String, String>> updates);
  Future<void> updateMemberDesignations(List<Map<String, String>> updates);
  Future<void> deletePendingMember(String userId);
}

class MemberRemoteDataSourceImpl implements MemberRemoteDataSource {
  MemberRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ManagedMemberModel>> getPendingMembers() =>
      _fetchMembers(ApiEndpoints.pendingMembers);

  @override
  Future<List<ManagedMemberModel>> getAllMembers() =>
      _fetchMembers(ApiEndpoints.allMembers);

  Future<List<ManagedMemberModel>> _fetchMembers(String endpoint) async {
    final response = await _dio.get<dynamic>(endpoint);
    final data = response.data;
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (item) =>
                ManagedMemberModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }
    if (data is Map && data['data'] == null) {
      return const [];
    }
    throw const SerializationException('Invalid members response payload.');
  }

  @override
  Future<void> updateMemberStatuses(List<Map<String, String>> updates) async {
    await _dio.patch<dynamic>(ApiEndpoints.updateMemberStatus, data: updates);
  }

  @override
  Future<void> updateMemberDesignations(
    List<Map<String, String>> updates,
  ) async {
    await _dio.patch<dynamic>(
      ApiEndpoints.updateMemberDesignation,
      data: updates,
    );
  }

  @override
  Future<void> deletePendingMember(String userId) async {
    await _dio.delete<dynamic>(ApiEndpoints.deleteMember(userId));
  }
}
