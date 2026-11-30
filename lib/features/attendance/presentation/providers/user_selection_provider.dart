import 'package:flutter/foundation.dart';

import '../../domain/entities/attendance_entities.dart';
import '../../domain/usecases/attendance_usecases.dart';

class UserSelectionProvider with ChangeNotifier {
  UserSelectionProvider(this._fetchMembersUseCase);

  final FetchAttendanceMembersUseCase _fetchMembersUseCase;

  List<Member> _allMembers = [];
  List<Member> _filteredMembers = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  bool _disposed = false;

  List<Member> get allMembers => _allMembers;
  List<Member> get filteredMembers => _filteredMembers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  Future<void> fetchMembers() async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _fetchMembersUseCase('General');
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (members) {
        _allMembers = members;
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

  void clearError() {
    _error = null;
    _safeNotify();
  }

  void _applyFilter() {
    final q = _searchQuery.toLowerCase();
    if (q.isEmpty) {
      _filteredMembers = List<Member>.from(_allMembers);
      return;
    }
    _filteredMembers =
        _allMembers
            .where(
              (m) =>
                  m.name.toLowerCase().contains(q) ||
                  m.domain.toLowerCase().contains(q) ||
                  m.roll.toLowerCase().contains(q),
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
