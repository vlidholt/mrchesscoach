import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'device_calls.dart';
import 'local_device.dart';

/// Opens the game's own database. Null on phones and tablets, for which the
/// chess engine has not been built yet.
Future<Device?> openDevice() async {
  if (!Platform.isMacOS && !Platform.isWindows && !Platform.isLinux) {
    return null;
  }
  try {
    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    return await LocalDevice.open('${directory.path}/offline.db');
  } catch (error) {
    debugPrint('Cannot play offline: $error');
    return null;
  }
}
