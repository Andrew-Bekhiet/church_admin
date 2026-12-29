import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/auth/presentation/screens/email_verification_screen.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/services/router/support/route_guard_inputs_fixture.dart';
import '../../../../fakes/in_memory_auth_repository.dart';
import '../../../../utils.dart';
import '../../support/sign_in_fixture.dart';
import 'email_verification_screen_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<AuthBloc>(),
  MockSpec<AuthStorage>(),
  MockSpec<ConnectivityService>(),
  MockSpec<DatabaseService>(),
  MockSpec<UserPreferencesService>(),
  MockSpec<NotificationsService>(),
  MockSpec<LoggingService>(),
])
void main() {
  late ProviderContainer container;

  setUpAll(SignInFixture.registerFallbackValues);
  setUp(() => provideDummy<AuthState>(const AuthUnauthenticated()));

  tearDown(defaultTearDown);

  group('Email Verification Screen =>', () {
    const email = 'email@example.com';

    testWidgets('confirming goes on once the link in the mail was opened', (
      tester,
    ) async {
      final signIn = SignInFixture(
        InMemoryAuthRepository(signedInEmail: email),
      );
      await signIn.pumpScreen(tester, const EmailVerificationScreen());
      final verifiedBefore = signIn.bloc.currentUser?.emailVerified;
      signIn.accounts.emailsConfirmedInTheInbox.add(email);

      await tester.tap(
        find.byKey(EmailVerificationScreenKeys.confirmEmailButtonKey),
      );
      await tester.pumpAndSettle();

      expect(verifiedBefore, isFalse);
      expect(signIn.bloc.currentUser?.emailVerified, isTrue);
      signIn.close();
    });

    testWidgets('asking again mails another verification to the user', (
      tester,
    ) async {
      final signIn = SignInFixture(
        InMemoryAuthRepository(signedInEmail: email),
      );
      await signIn.pumpScreen(tester, const EmailVerificationScreen());

      await tester.dragUntilVisible(
        find.byKey(EmailVerificationScreenKeys.resendEmailButtonKey),
        find.byType(SingleChildScrollView),
        const Offset(0, -150),
      );
      await tester.tap(
        find.byKey(EmailVerificationScreenKeys.resendEmailButtonKey),
      );
      await tester.pumpAndSettle();

      expect(signIn.accounts.verificationsSentTo, [email]);
      signIn.close();
    });
  });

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
            const EmailVerificationRoute().redirect(
              RouteGuardInputsFixture.lookingAt(
                container.read(authBlocProvider),
              ),
            ),
            const LoginRoute(),
          );
        },
      );

      test(
        'Signed In User: Email Not Verified',
        () async {
          final overrides = [
            _setUpAuthBloc(emailVerified: false),
            _setUpAuthStorage(),
          ];

          container = initGlobalProviderContainer(overrides);

          expect(
            const EmailVerificationRoute().redirect(
              RouteGuardInputsFixture.lookingAt(
                container.read(authBlocProvider),
              ),
            ),
            null,
          );
        },
      );

      test(
        'Signed In User: Email Verified',
        () async {
          final overrides = [
            _setUpAuthBloc(),
            _setUpAuthStorage(),
          ];

          container = initGlobalProviderContainer(overrides);

          expect(
            const EmailVerificationRoute().redirect(
              RouteGuardInputsFixture.lookingAt(
                container.read(authBlocProvider),
              ),
            ),
            isNotNull,
          );
        },
      );
    },
  );
}

Override _setUpAuthStorage() {
  final mock = MockAuthStorage();
  when(mock.getPasswordHash()).thenAnswer((_) async => 'hash-password1234');

  return authStorageProvider.overrideWithValue(mock);
}

Override _setUpAuthBloc({bool isSignedIn = true, bool emailVerified = true}) {
  final authBloc = MockAuthBloc();

  if (isSignedIn) {
    final user = AuthUser(
      uid: 'uid',
      email: 'email',
      emailVerified: emailVerified,
      idToken: 'token',
      claims: {},
    );
    when(authBloc.userStream).thenAnswer(
      (_) => BehaviorSubject.seeded(
        user,
      ),
    );
    when(authBloc.currentUser).thenReturn(
      user,
    );

    when(authBloc.state).thenReturn(
      AuthAuthenticated(
        authUser: user,
      ),
    );
  }

  when(authBloc.stream).thenAnswer((_) => Stream.value(authBloc.state));
  when(authBloc.isSignedIn).thenReturn(isSignedIn);

  return authBlocProvider.overrideWithValue(authBloc);
}
