import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_remote_datasource.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  const NoticeRepositoryImpl(this._remoteDataSource);

  final NoticeRemoteDataSource _remoteDataSource;

  @override
  Future<Result<NoticePage>> fetchNotices({int page = 1, int limit = 6}) async {
    try {
      final result = await _remoteDataSource.fetchNotices(
        page: page,
        limit: limit,
      );
      return Success(result);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<Notice>> uploadNotice({
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    try {
      final notice = await _remoteDataSource.uploadNotice(
        title: title,
        description: description,
        attachmentLink: attachmentLink,
      );
      return Success(notice);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<Notice>> editNotice({
    required String id,
    required String title,
    required String description,
    String? attachmentLink,
  }) async {
    try {
      final notice = await _remoteDataSource.editNotice(
        id: id,
        title: title,
        description: description,
        attachmentLink: attachmentLink,
      );
      return Success(notice);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteNotice(String id) async {
    try {
      await _remoteDataSource.deleteNotice(id);
      return const Success(null);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }
}
