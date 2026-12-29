part of 'package:church_admin/src/core/services/router/app_route.dart';

class MyAccountRoute extends HomeChildRoute {
  static const String routePath = '/my_account';

  @override
  String get path => routePath;

  const MyAccountRoute();

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (_, ref, _) => BlocBuilder<AuthBloc, AuthState>(
        bloc: ref.read(authBlocProvider),
        builder: (context, state) {
          final (userId, userData) = switch (state.unwrapped) {
            AuthAuthenticated(:final authUser, :final userData) => (
              userData?.uid ?? authUser.hasuraUserId,
              userData,
            ),
            _ => (null, null),
          };

          if (userId == null) {
            return Scaffold(
              appBar: AppBar(),
              body: Center(
                child: Text(
                  Translations.of(context).home.myAccount.signInRequired,
                ),
              ),
            );
          }

          return ViewUser(userId: userId, user: userData);
        },
      ),
    );
  }
}
