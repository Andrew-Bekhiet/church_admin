import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/route_guard_inputs.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../core/services/router/support/route_guard_inputs_fixture.dart';

class _MockAuthBloc extends Mock implements AuthBloc {}

class _MockLocalAuthService extends Mock implements LocalAuthService {}

void main() {
  setUpAll(() => registerFallbackValue(const HomeScreenRoute()));

  const authUser = AuthUser(
    uid: 'uid',
    email: 'email',
    emailVerified: true,
    idToken: 'idToken',
  );
  const userData = User(uid: 'uid', email: 'email', name: 'name');

  late _MockLocalAuthService localAuthService;
  late RouteGuardInputs inputs;

  void setUpRoute(AuthState authState, {bool shouldAuthenticate = true}) {
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(authState);

    localAuthService = _MockLocalAuthService();
    when(
      () => localAuthService.shouldAuthenticate,
    ).thenReturn(shouldAuthenticate);
    when(
      () => localAuthService.shouldAuthenticateForRoute(any()),
    ).thenReturn(false);

    inputs = RouteGuardInputsFixture.lookingAt(
      authBloc,
      localAuthService: localAuthService,
    );
  }

  tearDown(resetMocktailState);

  test('signed-out users return to login', () {
    setUpRoute(const AuthUnauthenticated());

    expect(const BiometricsAuthRoute().redirect(inputs), const LoginRoute());
  });

  test('an account requiring local auth stays on the lock screen', () {
    setUpRoute(const AuthAuthenticated(authUser: authUser, userData: userData));

    expect(const BiometricsAuthRoute().redirect(inputs), isNull);
  });

  test('an unlocked account continues to the requested route', () {
    setUpRoute(
      const AuthAuthenticated(authUser: authUser, userData: userData),
      shouldAuthenticate: false,
    );

    expect(
      const BiometricsAuthRoute(next: SettingsRoute()).redirect(inputs),
      const SettingsRoute(),
    );
  });

  test('an unlocked account without a next route returns home', () {
    setUpRoute(
      const AuthAuthenticated(authUser: authUser, userData: userData),
      shouldAuthenticate: false,
    );

    expect(
      const BiometricsAuthRoute().redirect(inputs),
      const HomeScreenRoute(),
    );
  });

  test(
    'a protected next route keeps an unlocked account on the lock screen',
    () {
      setUpRoute(
        const AuthAuthenticated(authUser: authUser, userData: userData),
        shouldAuthenticate: false,
      );
      when(
        () =>
            localAuthService.shouldAuthenticateForRoute(const SettingsRoute()),
      ).thenReturn(true);

      expect(
        const BiometricsAuthRoute(next: SettingsRoute()).redirect(inputs),
        isNull,
      );
    },
  );
}
