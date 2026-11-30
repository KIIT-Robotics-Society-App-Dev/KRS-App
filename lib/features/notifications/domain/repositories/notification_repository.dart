import '../../../../core/error/result.dart';

abstract interface class NotificationRepository {
  Future<Result<void>> sendBroadcastNotification({
    required String title,
    required String body,
  });
}
