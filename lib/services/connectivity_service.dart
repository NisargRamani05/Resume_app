import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final isConnectedProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  
  // Initial check
  final initialStatus = await connectivity.checkConnectivity();
  yield !initialStatus.contains(ConnectivityResult.none);

  // Listen to changes
  await for (final statusList in connectivity.onConnectivityChanged) {
    if (statusList.contains(ConnectivityResult.none)) {
      yield false;
    } else {
      yield true;
    }
  }
});
