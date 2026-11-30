import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_datasource.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  const AttendanceRepositoryImpl(this._remoteDataSource);

  final AttendanceRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<Member>>> fetchMembers(String team) async {
    try {
      final members = await _remoteDataSource.fetchMembers(team);
      return Success(members);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> submitAttendanceSession(
    AttendanceSessionSubmission submission,
  ) async {
    try {
      await _remoteDataSource.submitAttendanceSession(submission);
      return const Success(null);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Attendance>>> fetchAllAttendance() async {
    try {
      final list = await _remoteDataSource.fetchAllAttendance();
      return Success(list);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Attendance>>> fetchAttendanceByDateRange({
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      final list = await _remoteDataSource.fetchAttendanceByDateRange(
        from: from,
        to: to,
      );
      return Success(list);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateUserAttendance({
    required String attendanceId,
    required String userId,
    required String status,
    String? remarks,
  }) async {
    try {
      await _remoteDataSource.updateUserAttendance(
        attendanceId: attendanceId,
        userId: userId,
        status: status,
        remarks: remarks,
      );
      return const Success(null);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteAttendanceRecord(String attendanceId) async {
    try {
      await _remoteDataSource.deleteAttendanceRecord(attendanceId);
      return const Success(null);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<UserAttendanceEntry>>> getUserAttendanceById(
    String userId,
  ) async {
    try {
      final records = await _remoteDataSource.getUserAttendanceById(userId);
      return Success(records);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }
}
