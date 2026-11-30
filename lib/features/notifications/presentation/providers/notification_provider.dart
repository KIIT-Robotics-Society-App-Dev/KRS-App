import 'package:flutter/foundation.dart';

import '../../../../core/error/result.dart';
import '../../domain/usecases/send_broadcast_notification_usecase.dart';

class NotificationProvider with ChangeNotifier {
  NotificationProvider(this._sendBroadcastUseCase);

  final SendBroadcastNotificationUseCase _sendBroadcastUseCase;

  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<Result<void>> sendBroadcastNotification({
    required String title,
    required String body,
  }) async {
    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _sendBroadcastUseCase(title: title, body: body);
    result.fold(
      onFailure: (failure) => _error = failure.message,
      onSuccess: (_) => _error = null,
    );
    _isLoading = false;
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
