import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Abstraction for network connectivity inspection and change notifications.
abstract interface class ConnectivityService {
  Future<bool> isConnected();
  Stream<List<ConnectivityResult>> get connectivityStream;
}

class ConnectivityServiceImpl implements ConnectivityService {
  ConnectivityServiceImpl({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> isConnected() async {
    final results = await _connectivity.checkConnectivity();
    return !results.contains(ConnectivityResult.none);
  }

  @override
  Stream<List<ConnectivityResult>> get connectivityStream =>
      _connectivity.onConnectivityChanged;
}
