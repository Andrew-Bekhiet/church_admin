import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';

class AnalyticsInit implements Initializer {
  const AnalyticsInit();

  @override
  Future<void> initialize() async {
    await AnalyticsService.I.initialize();
  }
}
