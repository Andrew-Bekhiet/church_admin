import 'dart:async';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart';

class AndroidAlarmManagerInit implements Initializer {
  const AndroidAlarmManagerInit();

  @override
  Future<void> initialize(Ref ref) async {
    if (kIsWeb) return;

    final currentPlatformService = ref.read(
      currentPlatformServiceProvider,
    );

    final isAndroid = currentPlatformService.isAndroid;
    if (!isAndroid) return;

    final initialized = await AndroidAlarmManager.initialize();

    if (isAndroid && !initialized) {
      throw Exception('AndroidAlarmManager failed to initialize');
    }
  }
}
