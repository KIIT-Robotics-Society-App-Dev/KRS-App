import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._remoteDataSource);

  final NotificationRemoteDataSource _remoteDataSource;

  @override
  Future<Result<void>> sendBroadcastNotification({
    required String title,
    required String body,
  }) async {
    try {
      await _remoteDataSource.sendBroadcastNotification(
        title: title,
        body: body,
      );
      return const Success(null);
    } catch (e) {
      return ErrorResult(ErrorMapper.toFailure(e));
    }
  }
}
