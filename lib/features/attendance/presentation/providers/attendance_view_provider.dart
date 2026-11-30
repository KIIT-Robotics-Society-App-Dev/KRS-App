import 'package:flutter/foundation.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/usecases/attendance_usecases.dart';

class AttendanceViewProvider with ChangeNotifier {
  AttendanceViewProvider({
    required FetchAllAttendanceUseCase fetchAllAttendanceUseCase,
    required UpdateUserAttendanceUseCase updateUserAttendanceUseCase,
    required DeleteAttendanceRecordUseCase deleteAttendanceRecordUseCase,
  }) : _fetchAllAttendanceUseCase = fetchAllAttendanceUseCase,
       _updateUserAttendanceUseCase = updateUserAttendanceUseCase,
       _deleteAttendanceRecordUseCase = deleteAttendanceRecordUseCase;

  final FetchAllAttendanceUseCase _fetchAllAttendanceUseCase;
  final UpdateUserAttendanceUseCase _updateUserAttendanceUseCase;
  final DeleteAttendanceRecordUseCase _deleteAttendanceRecordUseCase;

  Attendance? _attendance;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  String? _selectedDomain;
  String? _selectedStatus;
  bool _hasUnsavedChanges = false;
  final Set<String> _changedUserIds = {};
  bool _disposed = false;

  Attendance? get attendance => _attendance;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  String? get selectedDomain => _selectedDomain;
  String? get selectedStatus => _selectedStatus;
  bool get hasUnsavedChanges => _hasUnsavedChanges;
  int get changedRecordsCount => _changedUserIds.length;

  set selectedDomain(String? value) {
    _selectedDomain = value;
    _safeNotify();
  }

  set selectedStatus(String? value) {
    _selectedStatus = value;
    _safeNotify();
  }

  List<AttendanceRecord> get filteredRecords {
    final records =
        _attendance?.attendanceRecords ?? const <AttendanceRecord>[];
    return records.where((record) {
      final matchesDomain =
          _selectedDomain == null || record.domain == _selectedDomain;
      final matchesStatus =
          _selectedStatus == null || record.status == _selectedStatus;
      return matchesDomain && matchesStatus;
    }).toList();
  }

  List<AttendanceRecord> get changedRecords {
    final records =
        _attendance?.attendanceRecords ?? const <AttendanceRecord>[];
    return records.where((r) => _changedUserIds.contains(r.userId)).toList();
  }

  bool get canSave {
    if (!_hasUnsavedChanges) return false;
    for (final record in changedRecords) {
      if (record.status == AttendanceStatus.absentWithReason.value &&
          (record.remarks == null || record.remarks!.trim().isEmpty)) {
        return false;
      }
    }
    return true;
  }

  Future<void> fetchAttendance(String date, String topic) async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _fetchAllAttendanceUseCase();
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (all) {
        Attendance? found;
        for (final item in all) {
          if (item.date == date && item.topic == topic) {
            found = item;
            break;
          }
        }
        _attendance = found;
        _hasUnsavedChanges = false;
        _changedUserIds.clear();
        _error = null;
      },
    );

    _isLoading = false;
    _safeNotify();
  }

  void updateRecordStatusAndReason(
    String userId,
    String newStatus,
    String? newReason,
  ) {
    if (_attendance == null) return;
    final updatedRecords =
        _attendance!.attendanceRecords.map((record) {
          if (record.userId != userId) return record;
          final isWithReason =
              newStatus == AttendanceStatus.absentWithReason.value;
          return record.copyWith(
            status: newStatus,
            remarks: isWithReason ? newReason : null,
            clearRemarks: !isWithReason,
          );
        }).toList();

    _attendance = Attendance(
      id: _attendance!.id,
      date: _attendance!.date,
      topic: _attendance!.topic,
      categoryType: _attendance!.categoryType,
      team: _attendance!.team,
      attendanceRecords: updatedRecords,
    );
    _changedUserIds.add(userId);
    _hasUnsavedChanges = true;
    _safeNotify();
  }

  Future<Result<void>> saveAllChanges() async {
    final current = _attendance;
    if (current == null) {
      return const Success(null);
    }

    _isSaving = true;
    _error = null;
    _safeNotify();

    for (final record in changedRecords) {
      final result = await _updateUserAttendanceUseCase(
        attendanceId: current.id,
        userId: record.userId,
        status: record.status,
        remarks: record.remarks,
      );
      if (result.isFailure) {
        _error = result.failureOrNull?.message;
        _isSaving = false;
        _safeNotify();
        return result;
      }
    }

    markSaved();
    return const Success(null);
  }

  Future<Result<void>> deleteCurrentAttendance() async {
    final current = _attendance;
    if (current == null) {
      return const Success(null);
    }
    return _deleteAttendanceRecordUseCase(current.id);
  }

  void markSaved() {
    _hasUnsavedChanges = false;
    _changedUserIds.clear();
    _isSaving = false;
    _safeNotify();
  }

  void clearFilters() {
    _selectedDomain = null;
    _selectedStatus = null;
    _safeNotify();
  }

  bool isRecordChanged(String userId) => _changedUserIds.contains(userId);

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
