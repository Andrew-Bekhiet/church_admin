part of 'package:church_admin/src/core/services/router/app_route.dart';

class ForceUpdateRoute extends AppRoute {
  static const String routePath = '/force_update';

  @override
  String get path => routePath;

  const ForceUpdateRoute();

  @override
  Widget build(BuildContext context) => const ForceUpdateScreen();

  @override
  AppRoute? redirect(RouteGuardInputs inputs) {
    if (!inputs.featureFlags.mustForceUpdate) {
      return AppRoute.home;
    }

    return null;
  }
}
