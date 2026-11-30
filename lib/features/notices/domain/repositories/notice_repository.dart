import '../../../../core/error/result.dart';
import '../entities/notice.dart';

abstract interface class NoticeRepository {
  Future<Result<NoticePage>> fetchNotices({int page = 1, int limit = 6});

  Future<Result<Notice>> uploadNotice({
    required String title,
    required String description,
    String? attachmentLink,
  });

  Future<Result<Notice>> editNotice({
    required String id,
    required String title,
    required String description,
    String? attachmentLink,
  });

  Future<Result<void>> deleteNotice(String id);
}
