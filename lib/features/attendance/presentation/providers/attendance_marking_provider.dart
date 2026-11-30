import 'package:material_ui/material_ui.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/usecases/attendance_usecases.dart';

class AttendanceMarkingProvider with ChangeNotifier {
  AttendanceMarkingProvider({
    required FetchAttendanceMembersUseCase fetchMembersUseCase,
    required SubmitAttendanceSessionUseCase submitSessionUseCase,
  }) : _fetchMembersUseCase = fetchMembersUseCase,
       _submitSessionUseCase = submitSessionUseCase;

  final FetchAttendanceMembersUseCase _fetchMembersUseCase;
  final SubmitAttendanceSessionUseCase _submitSessionUseCase;

  List<Member> _members = [];
  Map<String, String> _selectedStatus = {};
  final Map<String, String> _remarks = {};
  final Map<String, bool> _isEditingRemarks = {};
  String? _expandedMemberId;
  final Map<String, TextEditingController> _remarkControllers = {};

  String _topic = '';
  DateTime _selectedDate = DateTime.now();
  String _categoryType = 'General';
  String _team = 'General';

  List<String> _availableDomains = [];
  String _selectedDomain = 'All Teams';
  String _searchQuery = '';
  List<Member> _filteredMembers = [];

  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  final Set<String> _highlightedMembers = {};
  bool _disposed = false;

  List<Member> get members => _members;
  Map<String, String> get selectedStatus => _selectedStatus;
  Map<String, String> get remarks => _remarks;
  Map<String, bool> get isEditingRemarks => _isEditingRemarks;
  String? get expandedMemberId => _expandedMemberId;
  String get topic => _topic;
  DateTime get selectedDate => _selectedDate;
  String get categoryType => _categoryType;
  String get team => _team;
  List<String> get availableDomains => _availableDomains;
  String get selectedDomain => _selectedDomain;
  String get searchQuery => _searchQuery;
  List<Member> get filteredMembers => _filteredMembers;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  Set<String> get highlightedMembers => _highlightedMembers;

  void setAttendanceSession({
    required String topic,
    required DateTime date,
    required String categoryType,
    required String team,
  }) {
    _topic = topic;
    _selectedDate = date;
    _categoryType = categoryType;
    _team = team;
  }

  Future<Result<void>> fetchMembersForAttendance() async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _fetchMembersUseCase(_team);
    result.fold(
      onFailure: (failure) {
        _error = failure.message;
      },
      onSuccess: (fetched) {
        _members =
            (_categoryType == 'Domain' && _team != 'General')
                ? fetched.where((m) => m.domain == _team).toList()
                : fetched;
        _selectedStatus = {for (final m in _members) m.id: ''};
        _remarks.clear();
        _isEditingRemarks.clear();
        _highlightedMembers.clear();
        disposeControllers();
        for (final m in _members) {
          _remarkControllers[m.id] = TextEditingController();
        }
        _availableDomains = [
          'All Teams',
          ..._members.map((m) => m.domain).toSet().toList()..sort(),
        ];
        _selectedDomain = 'All Teams';
        _searchQuery = '';
        _updateFilteredMembers();
      },
    );

    _isLoading = false;
    _safeNotify();
    return result;
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    _updateFilteredMembers();
    _safeNotify();
  }

  void updateSelectedDomain(String domain) {
    _selectedDomain = domain;
    _updateFilteredMembers();
    _safeNotify();
  }

  void _updateFilteredMembers() {
    final q = _searchQuery.toLowerCase();
    _filteredMembers =
        _members.where((member) {
          final matchesDomain =
              _selectedDomain == 'All Teams' ||
              member.domain == _selectedDomain;
          final matchesSearch =
              q.isEmpty ||
              member.name.toLowerCase().contains(q) ||
              member.roll.toLowerCase().contains(q);
          return matchesDomain && matchesSearch;
        }).toList();
  }

  void updateMemberStatus(String memberId, String status) {
    _selectedStatus[memberId] = status;
    _highlightedMembers.remove(memberId);
    if (status != AttendanceStatus.absentWithReason.value) {
      clearRemarkForMember(memberId);
    }
    _safeNotify();
  }

  void updateMemberStatusWithReason(
    String memberId,
    String status,
    String reason,
  ) {
    _selectedStatus[memberId] = status;
    _remarks[memberId] = reason;
    _highlightedMembers.remove(memberId);
    _safeNotify();
  }

  void resetMemberStatus(String memberId) {
    _selectedStatus[memberId] = '';
    clearRemarkForMember(memberId);
    _safeNotify();
  }

  List<Member> getUnmarkedMembers() {
    return _members
        .where((m) => (_selectedStatus[m.id] ?? '').isEmpty)
        .toList();
  }

  void highlightUnmarkedMembers() {
    _highlightedMembers
      ..clear()
      ..addAll(getUnmarkedMembers().map((m) => m.id));
    _safeNotify();
  }

  Future<Result<void>> saveAttendance() async {
    _isSaving = true;
    _error = null;
    _safeNotify();

    final submission = AttendanceSessionSubmission(
      date: _selectedDate,
      topic: _topic,
      categoryType: _categoryType,
      team: _team,
      entries:
          _members
              .map(
                (m) => AttendanceMarkEntry(
                  userId: m.id,
                  status: _selectedStatus[m.id] ?? '',
                  remarks: _remarks[m.id] ?? '',
                ),
              )
              .toList(),
    );

    final result = await _submitSessionUseCase(submission);
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) => _error = null,
    );
    _isSaving = false;
    _safeNotify();
    return result;
  }

  void toggleExpanded(String memberId) {
    _expandedMemberId = _expandedMemberId == memberId ? null : memberId;
    _safeNotify();
  }

  void updateRemark(String memberId, String remark) {
    _remarks[memberId] = remark;
    _safeNotify();
  }

  void toggleEditingRemarks(String memberId) {
    _isEditingRemarks[memberId] = !(_isEditingRemarks[memberId] ?? false);
    _safeNotify();
  }

  void setEditingRemarks(String memberId, bool isEditing) {
    _isEditingRemarks[memberId] = isEditing;
    _safeNotify();
  }

  void clearRemarkForMember(String memberId) {
    _remarks.remove(memberId);
    _isEditingRemarks.remove(memberId);
    _remarkControllers[memberId]?.clear();
  }

  TextEditingController getRemarkController(String memberId) {
    return _remarkControllers.putIfAbsent(memberId, TextEditingController.new);
  }

  void disposeControllers() {
    for (final controller in _remarkControllers.values) {
      controller.dispose();
    }
    _remarkControllers.clear();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    disposeControllers();
    super.dispose();
  }
}
