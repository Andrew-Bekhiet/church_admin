part of 'package:church_admin/src/core/services/router/app_route.dart';

class LoginRoute extends AppRoute {
  static const String routePath = '/login';

  @override
  String get path => routePath;

  const LoginRoute();

  @override
  Widget build(BuildContext context) {
    return const LoginScreen();
  }

  @override
  AppRoute? redirect(RouteGuardInputs inputs) {
    switch (inputs.authBloc.state.unwrapped) {
      case AuthUnauthenticated():
        return null;

      default:
        return AppRoute.home;
    }
  }
}
