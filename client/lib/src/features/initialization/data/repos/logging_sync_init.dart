import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:riverpod/riverpod.dart';

class LoggingSyncInit implements Initializer {
  const LoggingSyncInit();

  @override
  Future<void> initialize(Ref ref) async {
    await ref
        .read(loggingServiceProvider)
        .startSyncingWithFeatureFlags(
          featureFlags: ref.read(featureFlagsRepoProvider),
          readUserPreferences: () =>
              ref.read(userPreferencesServiceProvider).toJson(),
        );
  }
}
