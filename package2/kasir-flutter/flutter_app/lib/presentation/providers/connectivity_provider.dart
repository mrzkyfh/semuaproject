import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityNotifier extends StateNotifier<bool> {
  final Connectivity _connectivity;

  ConnectivityNotifier(this._connectivity) : super(true) {
    _init();
  }

  void _init() {
    // Check initial connectivity
    _checkConnectivity();

    // Listen to connectivity changes
    _connectivity.onConnectivityChanged.listen((dynamic result) {
      _handleConnectivityChange(result);
    });
  }

  Future<void> _checkConnectivity() async {
    final dynamic result = await _connectivity.checkConnectivity();
    _handleConnectivityChange(result);
  }

  void _handleConnectivityChange(dynamic result) {
    bool isConnected = false;
    
    if (result is List) {
      // New API returns List<ConnectivityResult>
      isConnected = result.any((r) =>
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.ethernet);
    } else if (result is ConnectivityResult) {
      // Old API returns single ConnectivityResult
      isConnected = result == ConnectivityResult.mobile ||
          result == ConnectivityResult.wifi ||
          result == ConnectivityResult.ethernet;
    }

    state = isConnected;
  }

  Future<void> refresh() async {
    await _checkConnectivity();
  }
}

final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, bool>((ref) {
  return ConnectivityNotifier(Connectivity());
});
