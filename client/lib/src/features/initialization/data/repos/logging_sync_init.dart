import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';

class LoggingSyncInit implements Initializer {
  const LoggingSyncInit();

  @override
  Future<void> initialize() async {
    await LoggingService.I.startSyncingWithFeatureFlags(
      featureFlags: FeatureFlagsRepository.I,
      readUserPreferences: () => UserPreferencesService.I.toJson(),
    );
  }
}
