import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';

class DeviceInfoInit implements Initializer {
  const DeviceInfoInit();

  @override
  Future<void> initialize() async {
    await globalProviderContainer.read(deviceInfoServiceProvider.future);
  }
}
