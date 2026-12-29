import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:riverpod/riverpod.dart';

class AnalyticsInit implements Initializer {
  const AnalyticsInit();

  @override
  Future<void> initialize(Ref ref) async {
    await ref.read(analyticsServiceProvider).initialize();
  }
}
