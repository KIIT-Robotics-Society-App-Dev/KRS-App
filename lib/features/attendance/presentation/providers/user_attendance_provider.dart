import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/usecases/attendance_usecases.dart';

class UserAttendanceProvider with ChangeNotifier {
  UserAttendanceProvider(this._getUserAttendanceUseCase);

  final GetUserAttendanceUseCase _getUserAttendanceUseCase;

  List<UserAttendanceEntry> _attendanceRecords = [];
  bool _isLoading = false;
  String? _error;
  String _userName = '';
  String _userDomain = '';
  bool _disposed = false;

  List<UserAttendanceEntry> get attendanceRecords => _attendanceRecords;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get userName => _userName;
  String get userDomain => _userDomain;

  Future<void> fetchUserAttendance({
    required String userId,
    required String userName,
    required String userDomain,
  }) async {
    _isLoading = true;
    _error = null;
    _userName = userName;
    _userDomain = userDomain;
    _safeNotify();

    final result = await _getUserAttendanceUseCase(userId);
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (records) {
        _attendanceRecords = records;
        _error = null;
      },
    );
    _isLoading = false;
    _safeNotify();
  }

  void clearError() {
    _error = null;
    _safeNotify();
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Present Online':
        return AppColors.gold;
      case 'Absent':
      case 'Absent with reason':
        return Colors.red;
      default:
        return Colors.grey;
    }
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
