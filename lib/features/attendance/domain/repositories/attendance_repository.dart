import '../../../../core/error/result.dart';
import '../entities/attendance_entities.dart';

abstract interface class AttendanceRepository {
  Future<Result<List<Member>>> fetchMembers(String team);

  Future<Result<void>> submitAttendanceSession(
    AttendanceSessionSubmission submission,
  );

  Future<Result<List<Attendance>>> fetchAllAttendance();

  Future<Result<List<Attendance>>> fetchAttendanceByDateRange({
    required DateTime from,
    required DateTime to,
  });

  Future<Result<void>> updateUserAttendance({
    required String attendanceId,
    required String userId,
    required String status,
    String? remarks,
  });

  Future<Result<void>> deleteAttendanceRecord(String attendanceId);

  Future<Result<List<UserAttendanceEntry>>> getUserAttendanceById(
    String userId,
  );
}
