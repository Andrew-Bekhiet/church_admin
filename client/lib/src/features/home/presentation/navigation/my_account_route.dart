part of 'package:church_admin/src/core/services/router/app_route.dart';

class MyAccountRoute extends HomeChildRoute {
  static const String routePath = '/my_account';

  @override
  String get path => routePath;

  const MyAccountRoute();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      bloc: AuthBloc.I,
      builder: (_, state) {
        final authState = state.unwrapped;

        if (authState is! AuthAuthenticated) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
              child: Text('برجاء تسجيل الدخول للوصول إلى حسابك.'),
            ),
          );
        }

        final userData =
            authState.userData ??
            (throw StateError('Only a user with data opens their account'));

        return ViewUser(userId: userData.uid, user: userData);
      },
    );
  }
}
