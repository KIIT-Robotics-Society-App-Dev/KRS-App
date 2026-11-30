import 'package:flutter/foundation.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/notice.dart';
import '../../domain/usecases/notice_usecases.dart';

class NoticeProvider with ChangeNotifier {
  NoticeProvider({
    required FetchNoticesUseCase fetchNoticesUseCase,
    required UploadNoticeUseCase uploadNoticeUseCase,
    required EditNoticeUseCase editNoticeUseCase,
    required DeleteNoticeUseCase deleteNoticeUseCase,
  }) : _fetchNoticesUseCase = fetchNoticesUseCase,
       _uploadNoticeUseCase = uploadNoticeUseCase,
       _editNoticeUseCase = editNoticeUseCase,
       _deleteNoticeUseCase = deleteNoticeUseCase;

  final FetchNoticesUseCase _fetchNoticesUseCase;
  final UploadNoticeUseCase _uploadNoticeUseCase;
  final EditNoticeUseCase _editNoticeUseCase;
  final DeleteNoticeUseCase _deleteNoticeUseCase;

  NoticePage? _noticePage;
  int _currentPage = 1;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _error;
  bool _disposed = false;

  NoticePage? get noticePage => _noticePage;
  List<Notice> get notices => _noticePage?.notices ?? const [];
  int get currentPage => _currentPage;
  int get totalPages => _noticePage?.totalPages ?? 1;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

  Future<void> loadNotices({int page = 1, int limit = 6}) async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _fetchNoticesUseCase(page: page, limit: limit);
    result.fold(
      onFailure: (failure) {
        _error = failure.message;
      },
      onSuccess: (pageData) {
        _noticePage = pageData;
        _currentPage = pageData.page;
        _error = null;
      },
    );
    _isLoading = false;
    _safeNotify();
  }

  Future<Result<Notice>> uploadNotice({
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    _isSubmitting = true;
    _error = null;
    _safeNotify();

    final result = await _uploadNoticeUseCase(
      title: title,
      description: description,
      attachmentLink: attachmentLink,
    );
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (notice) {
        if (_noticePage != null) {
          _noticePage = NoticePage(
            page: _noticePage!.page,
            totalPages: _noticePage!.totalPages,
            totalNotices: _noticePage!.totalNotices + 1,
            notices: [notice, ..._noticePage!.notices],
          );
        }
      },
    );
    _isSubmitting = false;
    _safeNotify();
    return result;
  }

  Future<Result<Notice>> editNotice({
    required String id,
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    _isSubmitting = true;
    _error = null;
    _safeNotify();

    final result = await _editNoticeUseCase(
      id: id,
      title: title,
      description: description,
      attachmentLink: attachmentLink,
    );
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (updated) {
        if (_noticePage != null) {
          final updatedList =
              _noticePage!.notices
                  .map((n) => n.id == id ? updated : n)
                  .toList();
          _noticePage = NoticePage(
            page: _noticePage!.page,
            totalPages: _noticePage!.totalPages,
            totalNotices: _noticePage!.totalNotices,
            notices: updatedList,
          );
        }
      },
    );
    _isSubmitting = false;
    _safeNotify();
    return result;
  }

  Future<Result<void>> deleteNotice(String id, {int limit = 6}) async {
    _isSubmitting = true;
    _error = null;
    _safeNotify();

    final result = await _deleteNoticeUseCase(id);
    if (result.isSuccess) {
      final remainingCount = (_noticePage?.notices.length ?? 1) - 1;
      final targetPage =
          (remainingCount <= 0 && _currentPage > 1)
              ? _currentPage - 1
              : _currentPage;
      _isSubmitting = false;
      await loadNotices(page: targetPage, limit: limit);
      return result;
    }

    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) {},
    );
    _isSubmitting = false;
    _safeNotify();
    return result;
  }

  void clearError() {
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
