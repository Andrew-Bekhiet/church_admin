import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';

class LoggingSyncInit implements Initializer {
  const LoggingSyncInit();

  @override
  Future<void> initialize() async {
    await LoggingService.I.startSyncingWithFeatureFlags();
  }
}
