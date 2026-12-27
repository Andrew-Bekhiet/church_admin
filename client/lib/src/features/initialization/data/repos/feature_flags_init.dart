import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:riverpod/riverpod.dart';

class FeatureFlagsInit implements Initializer {
  const FeatureFlagsInit();

  @override
  Future<void> initialize(Ref ref) async {
    await ref.read(featureFlagsRepoProvider).initialize();
  }
}
