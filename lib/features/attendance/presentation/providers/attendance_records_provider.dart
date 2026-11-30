import 'package:flutter/foundation.dart';

import '../../domain/entities/attendance_entities.dart';
import '../../domain/usecases/attendance_usecases.dart';

class AttendanceRecordsProvider with ChangeNotifier {
  AttendanceRecordsProvider(this._fetchAllAttendanceUseCase);

  final FetchAllAttendanceUseCase _fetchAllAttendanceUseCase;

  List<Attendance> _allRecords = [];
  List<Attendance> _filteredRecords = [];
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  List<Attendance> get allRecords => _allRecords;
  List<Attendance> get filteredRecords => _filteredRecords;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchRecords() async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _fetchAllAttendanceUseCase();
    result.fold(
      onFailure: (failure) {
        _error = failure.message;
      },
      onSuccess: (records) {
        _allRecords = records;
        _applyFilter();
        _error = null;
      },
    );
    _isLoading = false;
    _safeNotify();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    _applyFilter();
    _safeNotify();
  }

  void clearSearch() {
    _searchQuery = '';
    _applyFilter();
    _safeNotify();
  }

  void _applyFilter() {
    final q = _searchQuery.toLowerCase();
    if (q.isEmpty) {
      _filteredRecords = List<Attendance>.from(_allRecords);
      return;
    }
    _filteredRecords =
        _allRecords
            .where(
              (a) =>
                  a.topic.toLowerCase().contains(q) ||
                  a.date.toLowerCase().contains(q),
            )
            .toList();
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
