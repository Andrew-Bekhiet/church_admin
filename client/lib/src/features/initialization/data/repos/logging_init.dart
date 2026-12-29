import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';

class LoggingInit implements Initializer {
  const LoggingInit();

  @override
  Future<void> initialize() async {
    await LoggingService.I.initialize();
  }
}
