import 'dart:async';

import 'package:eClassify/utils/api.dart';
import 'package:eClassify/utils/hive_utils.dart';

class LastSeenHeartbeat {
  LastSeenHeartbeat._();

  static Timer? _timer;

  static void start() {
    stop();
    if (!HiveUtils.isUserAuthenticated()) return;
    unawaited(Api.pingLastSeen());
    _timer = Timer.periodic(const Duration(seconds: 90), (_) {
      if (!HiveUtils.isUserAuthenticated()) {
        stop();
        return;
      }
      unawaited(Api.pingLastSeen());
    });
  }

  static void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
