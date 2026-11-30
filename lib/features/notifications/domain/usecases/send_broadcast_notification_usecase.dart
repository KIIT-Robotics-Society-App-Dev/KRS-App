import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../repositories/notification_repository.dart';

class SendBroadcastNotificationUseCase {
  const SendBroadcastNotificationUseCase(this._repository);

  final NotificationRepository _repository;

  Future<Result<void>> call({
    required String title,
    required String body,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty || trimmedBody.isEmpty) {
      return const ErrorResult(
        ValidationFailure('Title and message are required!'),
      );
    }
    return _repository.sendBroadcastNotification(
      title: trimmedTitle,
      body: trimmedBody,
    );
  }
}
