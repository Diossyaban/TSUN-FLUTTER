import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// Builds the `device` string stored in `absen_log.device`.
abstract final class DeviceLabel {
  static Future<String> resolve() async {
    try {
      final info = DeviceInfoPlugin();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = await info.androidInfo;
        return '${android.manufacturer} ${android.model} • Android ${android.version.release}';
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = await info.iosInfo;
        return '${ios.utsname.machine} • iOS ${ios.systemVersion}';
      }
      return defaultTargetPlatform.name;
    } catch (_) {
      return 'Flutter Mobile';
    }
  }
}
