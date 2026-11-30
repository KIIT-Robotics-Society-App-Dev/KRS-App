import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/validators.dart';
import '../entities/notice.dart';
import '../repositories/notice_repository.dart';

class FetchNoticesUseCase {
  const FetchNoticesUseCase(this._repository);

  final NoticeRepository _repository;

  Future<Result<NoticePage>> call({int page = 1, int limit = 6}) {
    return _repository.fetchNotices(page: page, limit: limit);
  }
}

class UploadNoticeUseCase {
  const UploadNoticeUseCase(this._repository);

  final NoticeRepository _repository;

  Future<Result<Notice>> call({
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedDesc = description.trim();
    final trimmedLink = attachmentLink?.trim();

    if (trimmedTitle.isEmpty || trimmedDesc.isEmpty) {
      return const ErrorResult(
        ValidationFailure('Title and description are required.'),
      );
    }
    if (trimmedDesc.length > AppConstants.maxNoticeDescriptionLength) {
      return const ErrorResult(
        ValidationFailure('Description must be 1000 characters or fewer.'),
      );
    }
    if (trimmedLink != null &&
        trimmedLink.isNotEmpty &&
        !Validators.isValidHttpUrl(trimmedLink)) {
      return const ErrorResult(
        ValidationFailure('Attachment link must be a valid URL (http/https).'),
      );
    }

    return _repository.uploadNotice(
      title: trimmedTitle,
      description: trimmedDesc,
      attachmentLink: trimmedLink,
    );
  }
}

class EditNoticeUseCase {
  const EditNoticeUseCase(this._repository);

  final NoticeRepository _repository;

  Future<Result<Notice>> call({
    required String id,
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedDesc = description.trim();
    final trimmedLink = attachmentLink?.trim();

    if (trimmedTitle.isEmpty || trimmedDesc.isEmpty) {
      return const ErrorResult(
        ValidationFailure('Title and description are required.'),
      );
    }
    if (trimmedDesc.length > AppConstants.maxNoticeDescriptionLength) {
      return const ErrorResult(
        ValidationFailure('Description must be 1000 characters or fewer.'),
      );
    }
    if (trimmedLink != null &&
        trimmedLink.isNotEmpty &&
        !Validators.isValidHttpUrl(trimmedLink)) {
      return const ErrorResult(
        ValidationFailure('Attachment link must be a valid URL (http/https).'),
      );
    }

    return _repository.editNotice(
      id: id,
      title: trimmedTitle,
      description: trimmedDesc,
      attachmentLink: trimmedLink,
    );
  }
}

class DeleteNoticeUseCase {
  const DeleteNoticeUseCase(this._repository);

  final NoticeRepository _repository;

  Future<Result<void>> call(String id) => _repository.deleteNotice(id);
}
