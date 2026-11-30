import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/managed_member.dart';
import '../../domain/usecases/member_usecases.dart';

class MemberManagementProvider with ChangeNotifier {
  MemberManagementProvider({
    required GetPendingMembersUseCase getPendingMembersUseCase,
    required GetAllMembersUseCase getAllMembersUseCase,
    required UpdateMemberStatusesUseCase updateStatusesUseCase,
    required UpdateMemberDesignationsUseCase updateDesignationsUseCase,
    required DeletePendingMemberUseCase deletePendingMemberUseCase,
  }) : _getPendingMembersUseCase = getPendingMembersUseCase,
       _getAllMembersUseCase = getAllMembersUseCase,
       _updateStatusesUseCase = updateStatusesUseCase,
       _updateDesignationsUseCase = updateDesignationsUseCase,
       _deletePendingMemberUseCase = deletePendingMemberUseCase;

  final GetPendingMembersUseCase _getPendingMembersUseCase;
  final GetAllMembersUseCase _getAllMembersUseCase;
  final UpdateMemberStatusesUseCase _updateStatusesUseCase;
  final UpdateMemberDesignationsUseCase _updateDesignationsUseCase;
  final DeletePendingMemberUseCase _deletePendingMemberUseCase;

  List<ManagedMember> _members = [];
  List<ManagedMember> _filteredMembers = [];
  String _searchQuery = '';
  String _selectedFilter = 'All';
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;

  final Set<String> _selectedMembers = {};
  final Map<String, bool> _memberStatus = {};
  final Map<String, String> _memberUpdates = {};
  bool _disposed = false;

  List<ManagedMember> get members => _members;
  List<ManagedMember> get filteredMembers => _filteredMembers;
  String get searchQuery => _searchQuery;
  String get selectedFilter => _selectedFilter;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  Set<String> get selectedMembers => _selectedMembers;
  Map<String, bool> get memberStatus => _memberStatus;
  Map<String, String> get memberUpdates => _memberUpdates;
  bool get hasChanges =>
      _selectedMembers.isNotEmpty || _memberUpdates.isNotEmpty;

  List<String> get availableDesignations => [
    'All',
    ...AppConstants.designations,
  ];

  List<String> get availableStatuses => ['All', ...AppConstants.memberStatuses];

  void clearState() {
    _members = [];
    _filteredMembers = [];
    _selectedMembers.clear();
    _memberStatus.clear();
    _memberUpdates.clear();
    _searchQuery = '';
    _selectedFilter = 'All';
    _isLoading = false;
    _isSaving = false;
    _error = null;
    _safeNotify();
  }

  Future<void> loadPendingMembers() async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _getPendingMembersUseCase();
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (loaded) {
        _members = loaded;
        _memberStatus.clear();
        _selectedMembers.clear();
        for (final member in _members) {
          _memberStatus[member.id] = true;
        }
        _updateFilteredMembers();
        _error = null;
      },
    );
    _isLoading = false;
    _safeNotify();
  }

  Future<void> loadAllMembers() async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _getAllMembersUseCase();
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (loaded) {
        _members = loaded;
        _memberUpdates.clear();
        _updateFilteredMembers();
        _error = null;
      },
    );
    _isLoading = false;
    _safeNotify();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    _updateFilteredMembers();
    _safeNotify();
  }

  void updateFilter(String filter) {
    _selectedFilter = filter;
    _updateFilteredMembers();
    _safeNotify();
  }

  void toggleMemberSelection(String memberId) {
    if (_selectedMembers.contains(memberId)) {
      _selectedMembers.remove(memberId);
    } else {
      _selectedMembers.add(memberId);
    }
    _safeNotify();
  }

  void updateMemberField(String memberId, String newValue) {
    _memberUpdates[memberId] = newValue;
    _safeNotify();
  }

  void clearMemberUpdate(String memberId) {
    if (_memberUpdates.remove(memberId) != null) {
      _safeNotify();
    }
  }

  Future<bool> deletePendingMember(String memberId) async {
    _error = null;
    final result = await _deletePendingMemberUseCase(memberId);
    var deleted = false;
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) {
        _members = _members.where((m) => m.id != memberId).toList();
        _selectedMembers.remove(memberId);
        _memberStatus.remove(memberId);
        _updateFilteredMembers();
        deleted = true;
      },
    );
    _safeNotify();
    return deleted;
  }

  Future<bool> submitApprovals() async {
    if (_selectedMembers.isEmpty) return false;

    _isSaving = true;
    _error = null;
    _safeNotify();

    final updates =
        _selectedMembers
            .map((id) => {'user_id': id, 'status': 'active'})
            .toList();
    final result = await _updateStatusesUseCase(updates);
    var success = false;

    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) {
        _members =
            _members.where((m) => !_selectedMembers.contains(m.id)).toList();
        _selectedMembers.clear();
        _updateFilteredMembers();
        success = true;
      },
    );

    _isSaving = false;
    _safeNotify();
    return success;
  }

  Future<bool> submitDesignationUpdates() async {
    if (_memberUpdates.isEmpty) return false;

    _isSaving = true;
    _error = null;
    _safeNotify();

    final updates =
        _memberUpdates.entries
            .map((e) => {'user_id': e.key, 'designation': e.value})
            .toList();
    final result = await _updateDesignationsUseCase(updates);
    var success = false;

    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) {
        _members =
            _members.map((m) {
              final updated = _memberUpdates[m.id];
              return updated != null ? m.copyWith(designation: updated) : m;
            }).toList();
        _memberUpdates.clear();
        _updateFilteredMembers();
        success = true;
      },
    );

    _isSaving = false;
    _safeNotify();
    return success;
  }

  Future<bool> submitStatusUpdates() async {
    if (_memberUpdates.isEmpty) return false;

    _isSaving = true;
    _error = null;
    _safeNotify();

    final updates =
        _memberUpdates.entries
            .map((e) => {'user_id': e.key, 'status': e.value})
            .toList();
    final result = await _updateStatusesUseCase(updates);
    var success = false;

    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) {
        _members =
            _members.map((m) {
              final updated = _memberUpdates[m.id];
              return updated != null ? m.copyWith(status: updated) : m;
            }).toList();
        _memberUpdates.clear();
        _updateFilteredMembers();
        success = true;
      },
    );

    _isSaving = false;
    _safeNotify();
    return success;
  }

  void _updateFilteredMembers() {
    final q = _searchQuery.toLowerCase();
    _filteredMembers =
        _members.where((member) {
          final matchesSearch =
              q.isEmpty ||
              member.name.toLowerCase().contains(q) ||
              member.email.toLowerCase().contains(q);
          final matchesFilter =
              _selectedFilter == 'All' ||
              member.designation == _selectedFilter ||
              member.status == _selectedFilter;
          return matchesSearch && matchesFilter;
        }).toList();
  }

  void clearData() {
    _members = [];
    _filteredMembers = [];
    _selectedMembers.clear();
    _memberStatus.clear();
    _memberUpdates.clear();
    _searchQuery = '';
    _selectedFilter = 'All';
    _error = null;
    _safeNotify();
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
