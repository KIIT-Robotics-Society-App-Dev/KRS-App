import 'package:dio/dio.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/attendance_entities.dart';
import '../models/attendance_models.dart';

abstract interface class AttendanceRemoteDataSource {
  Future<List<MemberModel>> fetchMembers(String team);

  Future<void> submitAttendanceSession(AttendanceSessionSubmission submission);

  Future<List<AttendanceModel>> fetchAllAttendance();

  Future<List<AttendanceModel>> fetchAttendanceByDateRange({
    required DateTime from,
    required DateTime to,
  });

  Future<void> updateUserAttendance({
    required String attendanceId,
    required String userId,
    required String status,
    String? remarks,
  });

  Future<void> deleteAttendanceRecord(String attendanceId);

  Future<List<UserAttendanceEntryModel>> getUserAttendanceById(String userId);
}

class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  AttendanceRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<MemberModel>> fetchMembers(String team) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.attendanceMembers,
      queryParameters: {'team': team},
    );
    final data = response.data;
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((item) => MemberModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    throw const SerializationException('Invalid members list payload.');
  }

  @override
  Future<void> submitAttendanceSession(
    AttendanceSessionSubmission submission,
  ) async {
    await _dio.post<dynamic>(
      ApiEndpoints.attendanceMark,
      data: {
        'date': submission.date.toIso8601String(),
        'topic': submission.topic,
        'categoryType': submission.categoryType,
        'team': submission.team,
        'attendanceRecords':
            submission.entries
                .map(
                  (e) => {
                    'user': e.userId,
                    'status': e.status,
                    'remarks': e.remarks,
                  },
                )
                .toList(),
      },
    );
  }

  @override
  Future<List<AttendanceModel>> fetchAllAttendance() async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.attendanceAll,
      options: Options(receiveTimeout: const Duration(seconds: 10)),
    );
    return _parseAttendanceList(response.data);
  }

  @override
  Future<List<AttendanceModel>> fetchAttendanceByDateRange({
    required DateTime from,
    required DateTime to,
  }) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.attendanceAll,
      queryParameters: {
        'from': DateFormatter.toApiRangeDate(from),
        'to': DateFormatter.toApiRangeDate(to),
      },
    );
    return _parseAttendanceList(response.data);
  }

  @override
  Future<void> updateUserAttendance({
    required String attendanceId,
    required String userId,
    required String status,
    String? remarks,
  }) async {
    await _dio.patch<dynamic>(
      ApiEndpoints.attendanceUpdateById,
      data: {
        'attendance_id': attendanceId,
        'user_id': userId,
        'status': status,
        if (remarks != null) 'remarks': remarks,
      },
    );
  }

  @override
  Future<void> deleteAttendanceRecord(String attendanceId) async {
    await _dio.delete<dynamic>(
      ApiEndpoints.attendanceDeleteRecord,
      data: {'attendance_id': attendanceId},
    );
  }

  @override
  Future<List<UserAttendanceEntryModel>> getUserAttendanceById(
    String userId,
  ) async {
    final response = await _dio.get<dynamic>(
      ApiEndpoints.userAttendanceById,
      queryParameters: {'user_id': userId},
    );
    final data = response.data;
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (item) => UserAttendanceEntryModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }
    if (data is Map && data['data'] == null) {
      return const [];
    }
    throw const SerializationException('Invalid user attendance payload.');
  }

  List<AttendanceModel> _parseAttendanceList(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (item) => AttendanceModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }
    throw const SerializationException('Invalid attendance records payload.');
  }
}
