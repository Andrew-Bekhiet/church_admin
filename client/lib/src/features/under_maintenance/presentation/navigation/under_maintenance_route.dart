part of 'package:church_admin/src/core/services/router/app_route.dart';

class UnderMaintenanceRoute extends AppRoute {
  static const String routePath = '/under_maintenance';

  @override
  String get path => routePath;

  const UnderMaintenanceRoute();

  @override
  Widget build(BuildContext context) => const UnderMaintenanceScreen();

  @override
  AppRoute? redirect(RouteGuardInputs inputs) {
    if (!inputs.featureFlags.isUnderMaintenance) {
      return AppRoute.home;
    }

    return null;
  }
}
