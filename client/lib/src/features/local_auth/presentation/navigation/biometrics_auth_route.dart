part of 'package:church_admin/src/core/services/router/app_route.dart';

class BiometricsAuthRoute extends AppRoute {
  static const String routePath = '/biometrics_auth';

  final AppRoute? next;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [next];

  const BiometricsAuthRoute({this.next});

  @override
  Widget build(BuildContext context) => BiometricsAuthScreen(next: next);

  @override
  AppRoute? redirect(RouteGuardInputs inputs) {
    final authBloc = inputs.authBloc;
    final localAuthService = inputs.localAuthService;
    final nextStillLocked = switch (next) {
      final next? => localAuthService.shouldAuthenticateForRoute(next),
      null => false,
    };

    switch (authBloc.state.unwrapped) {
      case AuthUnauthenticated():
        return const LoginRoute();

      case _ when localAuthService.shouldAuthenticate || nextStillLocked:
        return null;

      case _:
        return next ?? AppRoute.home;
    }
  }
}
