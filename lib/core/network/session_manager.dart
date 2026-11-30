import 'dart:async';

/// Broadcasts authentication session invalidation events so UI layers can
/// react cleanly when refresh fails or a session expires.
class SessionManager {
  final StreamController<void> _expiredController =
      StreamController<void>.broadcast();

  Stream<void> get onSessionExpired => _expiredController.stream;

  void notifySessionExpired() {
    if (!_expiredController.isClosed) {
      _expiredController.add(null);
    }
  }

  Future<void> dispose() async {
    await _expiredController.close();
  }
}
