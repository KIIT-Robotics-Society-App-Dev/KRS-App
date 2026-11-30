import 'package:flutter/foundation.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/mom.dart';
import '../../domain/usecases/mom_usecases.dart';

class MoMProvider with ChangeNotifier {
  MoMProvider({
    required FetchMoMsUseCase fetchMoMsUseCase,
    required UploadMoMUseCase uploadMoMUseCase,
    required EditMoMUseCase editMoMUseCase,
    required DeleteMoMUseCase deleteMoMUseCase,
  }) : _fetchMoMsUseCase = fetchMoMsUseCase,
       _uploadMoMUseCase = uploadMoMUseCase,
       _editMoMUseCase = editMoMUseCase,
       _deleteMoMUseCase = deleteMoMUseCase;

  final FetchMoMsUseCase _fetchMoMsUseCase;
  final UploadMoMUseCase _uploadMoMUseCase;
  final EditMoMUseCase _editMoMUseCase;
  final DeleteMoMUseCase _deleteMoMUseCase;

  List<MoM> _momList = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _error;
  bool _disposed = false;

  List<MoM> get momList => _momList;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

  Future<void> loadMoMs() async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    try {
      final result = await _fetchMoMsUseCase();
      result.fold(
        onFailure: (failure) => _error = failure.message,
        onSuccess: (items) {
          _momList = items;
          _error = null;
        },
      );
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<Result<String>> uploadMoM({
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async {
    _isSubmitting = true;
    _error = null;
    _safeNotify();

    final result = await _uploadMoMUseCase(
      title: title,
      docLink: docLink,
      domains: domains,
      meetType: meetType,
    );
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) => _error = null,
    );
    _isSubmitting = false;
    _safeNotify();
    return result;
  }

  Future<Result<String>> editMoM({
    required String id,
    required String title,
    required String docLink,
    required List<String> domains,
    required String meetType,
  }) async {
    _isSubmitting = true;
    _error = null;
    _safeNotify();

    final result = await _editMoMUseCase(
      id: id,
      title: title,
      docLink: docLink,
      domains: domains,
      meetType: meetType,
    );
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) => _error = null,
    );
    _isSubmitting = false;
    _safeNotify();
    return result;
  }

  Future<Result<String>> deleteMoM(String id) async {
    _isSubmitting = true;
    _error = null;
    _safeNotify();

    final result = await _deleteMoMUseCase(id);
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) {
        _momList = _momList.where((m) => m.id != id).toList();
        _error = null;
      },
    );
    _isSubmitting = false;
    _safeNotify();
    return result;
  }

  List<MoM> filterMoMs(String query) {
    final q = query.toLowerCase();
    return _momList
        .where((mom) => mom.title.toLowerCase().contains(q))
        .toList();
  }

  List<MoM> filterMoMsAdvanced({
    required String titleQuery,
    required String dateQuery,
    required String selectedType,
    required String selectedDomain,
  }) {
    final tQuery = titleQuery.toLowerCase();
    final dQuery = dateQuery.toLowerCase();
    final typeLower = selectedType.toLowerCase();
    final domainLower = selectedDomain.toLowerCase();

    return _momList.where((mom) {
      final titleMatch = mom.title.toLowerCase().contains(tQuery);
      final dateMatch =
          dQuery.isEmpty || mom.date.toLowerCase().contains(dQuery);
      final typeMatch =
          selectedType == 'All' || mom.meetingType.toLowerCase() == typeLower;
      final domainMatch =
          selectedDomain == 'All' ||
          mom.domains.any((d) => d.toLowerCase() == domainLower);
      return titleMatch && dateMatch && typeMatch && domainMatch;
    }).toList();
  }

  MoM? findById(String id) {
    for (final mom in _momList) {
      if (mom.id == id) return mom;
    }
    return null;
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
