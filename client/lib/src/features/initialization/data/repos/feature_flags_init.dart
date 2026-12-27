import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';

class FeatureFlagsInit implements Initializer {
  const FeatureFlagsInit();

  @override
  Future<void> initialize() async {
    await FeatureFlagsRepository.I.initialize();
  }
}
