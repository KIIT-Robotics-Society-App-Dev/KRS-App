import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/usecases/attendance_usecases.dart';

class AttendanceGatewayProvider with ChangeNotifier {
  AttendanceGatewayProvider(this._fetchByRangeUseCase);

  final FetchAttendanceByDateRangeUseCase _fetchByRangeUseCase;

  bool _isLoading = false;
  String? _error;
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;
  bool get canProceed => _fromDate != null && _toDate != null;

  void setFromDate(DateTime? date) {
    _fromDate = date;
    _error = null;
    _safeNotify();
  }

  void setToDate(DateTime? date) {
    _toDate = date;
    _error = null;
    _safeNotify();
  }

  void clearDates() {
    _fromDate = null;
    _toDate = null;
    _error = null;
    _safeNotify();
  }

  void clearError() {
    _error = null;
    _safeNotify();
  }

  Future<Result<List<Attendance>>> fetchAttendanceByRange() async {
    if (_fromDate == null || _toDate == null) {
      return const ErrorResult(
        ValidationFailure('Please select both from and to dates'),
      );
    }

    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _fetchByRangeUseCase(from: _fromDate!, to: _toDate!);
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) => _error = null,
    );
    _isLoading = false;
    _safeNotify();
    return result;
  }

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
