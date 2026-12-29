part of 'package:church_admin/src/core/services/router/app_route.dart';

class UpdateUserSpiritDataRoute extends AppRoute {
  static const String routePath = '/update_user_spirit_data';

  final Person? userData;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [userData];

  const UpdateUserSpiritDataRoute({this.userData});

  @override
  Widget build(BuildContext context) {
    if (userData case final userData?) {
      return UpdateUserSpiritDataScreen(userData: userData);
    }

    return Consumer(
      builder: (_, ref, _) => BlocBuilder<AuthBloc, AuthState>(
        bloc: ref.read(authBlocProvider),
        builder: (_, state) => switch (state.unwrapped) {
          AuthAuthenticated(userData: User(:final person?)) =>
            UpdateUserSpiritDataScreen(userData: person),
          _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
        },
      ),
    );
  }

  @override
  AppRoute? redirect(RouteGuardInputs inputs) {
    final authBloc = inputs.authBloc;

    switch (authBloc.state.unwrapped) {
      case AuthUnauthenticated():
        return const LoginRoute();

      case AuthAuthenticated(userData: User(person: null)):
        return const EditPersonRoute();

      case AuthAuthenticated(userData: User(:final person?))
          when person.spiritDataUpToDate():
        return AppRoute.home;

      case _:
        return null;
    }
  }
}
