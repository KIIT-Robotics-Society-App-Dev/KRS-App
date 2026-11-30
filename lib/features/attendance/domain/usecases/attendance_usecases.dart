import '../../../../core/error/result.dart';
import '../entities/attendance_entities.dart';
import '../repositories/attendance_repository.dart';

class FetchAttendanceMembersUseCase {
  const FetchAttendanceMembersUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<Result<List<Member>>> call(String team) =>
      _repository.fetchMembers(team);
}

class SubmitAttendanceSessionUseCase {
  const SubmitAttendanceSessionUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<Result<void>> call(AttendanceSessionSubmission submission) =>
      _repository.submitAttendanceSession(submission);
}

class FetchAllAttendanceUseCase {
  const FetchAllAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<Result<List<Attendance>>> call() => _repository.fetchAllAttendance();
}

class FetchAttendanceByDateRangeUseCase {
  const FetchAttendanceByDateRangeUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<Result<List<Attendance>>> call({
    required DateTime from,
    required DateTime to,
  }) => _repository.fetchAttendanceByDateRange(from: from, to: to);
}

class UpdateUserAttendanceUseCase {
  const UpdateUserAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<Result<void>> call({
    required String attendanceId,
    required String userId,
    required String status,
    String? remarks,
  }) => _repository.updateUserAttendance(
    attendanceId: attendanceId,
    userId: userId,
    status: status,
    remarks: remarks,
  );
}

class DeleteAttendanceRecordUseCase {
  const DeleteAttendanceRecordUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<Result<void>> call(String attendanceId) =>
      _repository.deleteAttendanceRecord(attendanceId);
}

class GetUserAttendanceUseCase {
  const GetUserAttendanceUseCase(this._repository);

  final AttendanceRepository _repository;

  Future<Result<List<UserAttendanceEntry>>> call(String userId) =>
      _repository.getUserAttendanceById(userId);
}
