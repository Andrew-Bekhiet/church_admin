part of 'package:church_admin/src/core/services/router/app_route.dart';

class ManageUsersRoute extends HomeChildRoute implements ExitAwareRoute {
  static const String routePath = '/manage_users';

  @override
  String get path => routePath;

  const ManageUsersRoute();

  @override
  Widget build(BuildContext context) => const ManageUsersScreen();

  @override
  AppRoute? redirect(RouteGuardInputs inputs) {
    if (!(inputs.authBloc.currentUserData?.canManageSomeUsers ?? false)) {
      return AppRoute.home;
    }

    if (inputs.localAuthService.shouldAuthenticateForRoute(this)) {
      return BiometricsAuthRoute(next: this);
    }

    return null;
  }

  @override
  void onExit(RouteGuardInputs inputs) =>
      inputs.localAuthService.revokeAuthForRoute(this);
}
