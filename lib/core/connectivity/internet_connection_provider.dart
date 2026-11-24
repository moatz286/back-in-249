import 'package:flutter_riverpod/legacy.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

final internetConnectionProvider = StateNotifierProvider<InternetConnectionNotifier, bool>((ref) {
  return InternetConnectionNotifier();
});

class InternetConnectionNotifier extends StateNotifier<bool> {
  final InternetConnection _internetConnection = InternetConnection();
  final bool _skipRealCheck;

  // `skipRealCheck` lets tests avoid the real connectivity probe (and its
  // background timers, which otherwise outlive the test and fail teardown).
  InternetConnectionNotifier({bool skipRealCheck = false})
      : _skipRealCheck = skipRealCheck,
        super(true) {
    if (!_skipRealCheck) {
      _initialize();
    }
  }

  Future<void> _initialize() async {
    // Check initial connection status
    state = await _internetConnection.hasInternetAccess;

    // Listen for connection changes
    _internetConnection.onStatusChange.listen((status) {
      state = status == InternetStatus.connected;
    });
  }
}