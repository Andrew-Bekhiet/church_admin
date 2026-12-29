import 'dart:async';

import 'package:church_admin/src/core/controllers/router_refresh_stream.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/app_router.dart';
import 'package:church_admin/src/core/services/router/route_guard_inputs.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:church_admin/src/features/auth/presentation/screens/login_screen.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rxdart/rxdart.dart';
import 'package:spot/spot.dart';

import '../../../../core/services/router/support/route_guard_inputs_fixture.dart';
import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/in_memory_auth_repository.dart';
import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';
import '../../support/sign_in_fixture.dart';
import 'login_screen_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<AuthBloc>(),
  MockSpec<AuthStorage>(),
  MockSpec<ConnectivityService>(),
  MockSpec<DatabaseService>(),
  MockSpec<UserPreferencesService>(),
  MockSpec<NotificationsService>(),
  MockSpec<LoggingService>(),
  MockSpec<PackageInfo>(),
])
void main() {
  late ProviderContainer container;

  setUpAll(SignInFixture.registerFallbackValues);
  setUp(() => provideDummy<AuthState>(const AuthUnauthenticated()));

  tearDown(defaultTearDown);

  group('Login Screen =>', () {
    const email = 'email@example.com';
    const password = r'1StrongPa$sword';

    Future<void> scrollToAndTap(WidgetTester tester, Key button) async {
      await tester.dragUntilVisible(
        find.byKey(button),
        find.byType(SingleChildScrollView),
        const Offset(0, -150),
      );
      await tester.tap(find.byKey(button));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'an existing account opens with its password, however the email is '
      'capitalised',
      (
        tester,
      ) async {
        final signIn = SignInFixture(
          InMemoryAuthRepository(passwordsByEmail: {email: password}),
        );
        await signIn.pumpScreen(tester, const LoginScreen());

        await tester.enterText(
          find.byKey(LoginScreenKeys.emailFieldKey),
          'Email@Example.com',
        );
        await tester.enterText(
          find.byKey(LoginScreenKeys.passwordFieldKey),
          password,
        );
        await scrollToAndTap(tester, LoginScreenKeys.loginSignupButtonKey);

        expect(signIn.bloc.currentUser?.email, email);
        signIn.close();
      },
    );

    testWidgets('signing up opens a new account and mails its verification', (
      tester,
    ) async {
      final signIn = SignInFixture(
        InMemoryAuthRepository(passwordsByEmail: {}),
      );
      await signIn.pumpScreen(tester, const LoginScreen());

      await scrollToAndTap(tester, LoginScreenKeys.switchLoginSignupButtonKey);
      await tester.enterText(find.byKey(LoginScreenKeys.emailFieldKey), email);
      await tester.enterText(
        find.byKey(LoginScreenKeys.passwordFieldKey),
        password,
      );
      await tester.enterText(
        find.byKey(LoginScreenKeys.passwordConfirmationFieldKey),
        password,
      );
      await scrollToAndTap(tester, LoginScreenKeys.loginSignupButtonKey);

      expect(signIn.bloc.currentUser?.email, email);
      expect(signIn.accounts.passwordsByEmail, {email: password});
      expect(signIn.accounts.verificationsSentTo, [email]);
      signIn.close();
    });

    testWidgets(
      'Forgot Password',
      (tester) async {
        final overrides = [
          _setUpAuthBloc(isSignedIn: false),
          _setUpAuthStorage(),
          _setUpRouterRefreshStream(),
          RouteGuardInputs.provider.overrideWith(
            (ref) => RouteGuardInputsFixture.lookingAt(
              ref.watch(authBlocProvider),
            ),
          ),
          _setUpLoggingService(),
          packageInfoPluginProvider.overrideWith((_) => MockPackageInfo()),
          featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
        ];

        container = initGlobalProviderContainer(overrides);

        await tester.pumpWidget(
          TestProviderScope(
            child: TranslationProvider(
              child: MaterialApp.router(
                routerConfig: container.read(AppRouter.provider),
              ),
            ),
          ),
        );

        await tester.dragUntilVisible(
          find.byKey(LoginScreenKeys.forgotPasswordButtonKey),
          find.byType(SingleChildScrollView),
          const Offset(0, -150),
        );
        await act.tap(
          spotKey(LoginScreenKeys.forgotPasswordButtonKey),
        );

        await tester.pumpAndSettle();

        spot<ForgotPasswordScreen>().existsOnce();
      },
    );
    group(
      'Route =>',
      () {
        test(
          'No Signed In User',
          () async {
            final overrides = [
              _setUpAuthBloc(isSignedIn: false),
              _setUpAuthStorage(),
            ];

            container = initGlobalProviderContainer(overrides);

            expect(
              const LoginRoute().redirect(
                RouteGuardInputsFixture.lookingAt(
                  container.read(authBlocProvider),
                ),
              ),
              null,
            );
          },
        );

        test(
          'Signed In User',
          () async {
            final overrides = [
              _setUpAuthBloc(),
              _setUpAuthStorage(),
            ];

            container = initGlobalProviderContainer(overrides);

            expect(
              const LoginRoute().redirect(
                RouteGuardInputsFixture.lookingAt(
                  container.read(authBlocProvider),
                ),
              ),
              const HomeScreenRoute(),
            );
          },
        );
      },
    );
  });
}

Override _setUpAuthStorage() {
  final mock = MockAuthStorage();
  when(mock.getPasswordHash()).thenAnswer((_) async => 'hash-password1234');

  return authStorageProvider.overrideWithValue(mock);
}

Override _setUpAuthBloc({bool isSignedIn = true}) {
  final authBloc = MockAuthBloc();
  final streamController = StreamController<AuthState>();

  if (isSignedIn) {
    const user = AuthUser(
      uid: 'uid',
      email: 'email',
      emailVerified: true,
      idToken: 'token',
    );
    when(authBloc.userStream).thenAnswer(
      (_) => BehaviorSubject.seeded(
        user,
      ),
    );
    when(authBloc.currentUser).thenReturn(
      user,
    );

    when(authBloc.state).thenReturn(const AuthAuthenticated(authUser: user));
  }

  when(authBloc.isSignedIn).thenReturn(isSignedIn);
  when(
    authBloc.add(
      const SignInWithEmailPassword(
        email: 'email@example.com',
        password: 'password',
      ),
    ),
  ).thenAnswer((_) {
    streamController.add(
      const AuthAuthenticated(
        authUser: AuthUser(
          uid: 'uid',
          email: 'email',
          emailVerified: true,
          idToken: 'token',
        ),
      ),
    );
  });

  return authBlocProvider.overrideWith((ref) {
    ref.onDispose(streamController.close);

    return authBloc;
  });
}

Override _setUpRouterRefreshStream() {
  return routerRefreshStreamProvider.overrideWithValue(
    RouterRefreshStream(const Stream<void>.empty()),
  );
}

Override _setUpLoggingService() {
  final loggingService = MockLoggingService();

  when(
    loggingService.navigatorObservers,
  ).thenReturn([NavigatorObserver()]);

  return loggingServiceProvider.overrideWithValue(loggingService);
}
