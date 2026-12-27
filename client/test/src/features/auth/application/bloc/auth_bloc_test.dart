import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../utils.dart';
import '../../support/auth_bloc_fixture.dart';
import 'auth_bloc_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<AuthStorage>(),
  MockSpec<FirebaseAuthRepository>(),
  MockSpec<DatabaseService>(),
  MockSpec<LocalAuthService>(),
  MockSpec<ConnectivityService>(),
  MockSpec<UsersDAO>(),
  MockSpec<FunctionsService>(),
])
void main() {
  group('AuthBloc =>', () {
    setUp(AuthBlocFixture.setUp);
    tearDown(defaultTearDown);

    group('initialization =>', () {
      blocTest<AuthBloc, AuthState>(
        'not logged in',
        setUp: () async {
          await AuthStorage.I.writeAuthDataToCache(null);
          await AuthStorage.I.writeUserToCache(null);
        },
        build: AuthBlocFixture.createAuthBloc,
        expect: () => [
          isA<AuthUnauthenticated>(),
        ],
        verify: (bloc) {
          expect(bloc.currentUser, isNull);
          expect(bloc.currentUserData, isNull);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'logged in',
        build: AuthBlocFixture.createAuthBloc,
        expect: () => [
          isA<AuthAuthenticated>()
              .having(
                (s) => s.authUser,
                'authUser',
                AuthBlocFixture.initialAuthUser,
              )
              .having(
                (s) => s.userData,
                'userData',
                AuthBlocFixture.initialUserData,
              ),
        ],
        verify: (bloc) {
          expect(bloc.currentUser, AuthBlocFixture.initialAuthUser);
          expect(bloc.currentUserData, AuthBlocFixture.initialUserData);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'no cached user',
        build: () => AuthBlocFixture.createAuthBloc(noCachedUser: true),
        expect: () => [
          isA<AuthUnauthenticated>(),
        ],
        verify: (bloc) {
          expect(bloc.currentUser, isNull);
          expect(bloc.currentUserData, isNull);
        },
      );
    });

    group('sign in/out =>', () {
      blocTest<AuthBloc, AuthState>(
        'signing in a user whose account is already claimed raises no error',
        setUp: () {
          final functionsMock = globalProviderContainer.read(
            functionsServiceProvider,
          ) as MockFunctionsService;
          when(functionsMock.tryClaimAccount()).thenAnswer(
            (_) async =>
                throw StateError('Account already exists for this user'),
          );
        },
        build: () => AuthBlocFixture.createAuthBloc(noCachedUser: true),
        act: (bloc) => bloc.add(
          const SignInWithEmailPassword(
            email: 'email',
            password: 'password',
          ),
        ),
        wait: const Duration(milliseconds: 100),
        errors: () => isEmpty,
        verify: (bloc) => expect(
          bloc.state,
          isA<AuthAuthenticated>().having(
            (s) => s.userData,
            'userData',
            AuthBlocFixture.initialUserData,
          ),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'sign in with email and password',
        build: () => AuthBlocFixture.createAuthBloc(noCachedUser: true),
        act: (bloc) => bloc.add(
          const SignInWithEmailPassword(
            email: 'email',
            password: 'password',
          ),
        ),
        expect: () => [
          isA<AuthUnauthenticated>(),
          isA<AuthLoading>(),
          isA<AuthAuthenticated>()
              .having(
                (s) => s.authUser,
                'authUser',
                AuthBlocFixture.initialAuthUser,
              )
              .having((s) => s.userData, 'userData', isNull),
          isA<AuthAuthenticated>()
              .having(
                (s) => s.authUser,
                'authUser',
                AuthBlocFixture.initialAuthUser,
              )
              .having(
                (s) => s.userData,
                'userData',
                AuthBlocFixture.initialUserData,
              ),
        ],
        verify: (bloc) {
          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;

          verifyInOrder([
            mockRepo.signInWithEmailPassword(
              email: 'email',
              password: 'password',
            ),
            AuthStorage.I.saveUserPasswordHash('email', 'password'),
          ]);

          verify(
            AuthStorage.I.writeSessionToCache(
              AuthBlocFixture.initialAuthUser,
              AuthBlocFixture.initialUserData,
            ),
          );
        },
      );

      blocTest<AuthBloc, AuthState>(
        'a failed sign in is tracked with why it failed',
        setUp: () {
          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          when(
            mockRepo.signInWithEmailPassword(
              email: 'email',
              password: 'wrong',
            ),
          ).thenThrow(const IncorrectCredentialsException(null, null));
        },
        build: () => AuthBlocFixture.createAuthBloc(noCachedUser: true),
        act: (bloc) => bloc.add(
          const SignInWithEmailPassword(email: 'email', password: 'wrong'),
        ),
        verify: (_) => expect(
          AuthBlocFixture.analytics.trackedEvents.single,
          isA<SignInSubmit>().having(
            (event) => event.outcome,
            'outcome',
            isA<AuthAttemptFailed>().having(
              (failed) => failed.kind,
              'kind',
              'incorrect_credentials',
            ),
          ),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a sign in that succeeds is tracked as succeeded even when saving '
        'the password hash fails afterwards',
        setUp: () {
          when(
            AuthStorage.I.saveUserPasswordHash('email', 'password'),
          ).thenThrow(StateError('keychain unavailable'));
        },
        build: () => AuthBlocFixture.createAuthBloc(noCachedUser: true),
        act: (bloc) => bloc.add(
          const SignInWithEmailPassword(
            email: 'email',
            password: 'password',
          ),
        ),
        verify: (_) => expect(
          AuthBlocFixture.analytics.trackedEvents
              .whereType<SignInSubmit>()
              .single
              .outcome,
          isA<AuthAttemptSucceeded>(),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'sign up with email and password',
        setUp: () {
          final oldUser = AuthBlocFixture.initialAuthUser;
          AuthBlocFixture.initialAuthUser = AuthBlocFixture.initialAuthUser
              .copyWith(emailVerified: false);

          addTearDown(() => AuthBlocFixture.initialAuthUser = oldUser);
        },
        build: () => AuthBlocFixture.createAuthBloc(noCachedUser: true),
        act: (bloc) => bloc.add(
          const SignUpWithEmailPassword(
            email: 'email',
            password: 'password',
          ),
        ),
        expect: () => [
          isA<AuthUnauthenticated>(),
          isA<AuthLoading>(),
          isA<AuthAuthenticated>()
              .having(
                (s) => s.authUser,
                'authUser',
                AuthBlocFixture.initialAuthUser,
              )
              .having((s) => s.userData, 'userData', isNull),
          isA<AuthAuthenticated>()
              .having(
                (s) => s.authUser,
                'authUser',
                AuthBlocFixture.initialAuthUser,
              )
              .having(
                (s) => s.userData,
                'userData',
                AuthBlocFixture.initialUserData,
              ),
        ],
        verify: (bloc) {
          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;

          verifyInOrder([
            mockRepo.signUpWithEmailPassword(
              email: 'email',
              password: 'password',
            ),
            AuthStorage.I.saveUserPasswordHash('email', 'password'),
            mockRepo.sendEmailVerification(),
          ]);

          verify(
            AuthStorage.I.writeSessionToCache(
              AuthBlocFixture.initialAuthUser,
              AuthBlocFixture.initialUserData,
            ),
          );
        },
      );

      blocTest<AuthBloc, AuthState>(
        'signing out ends the session',
        setUp: () async {
          await AuthStorage.I.writeAuthDataToCache(
            AuthBlocFixture.initialAuthUser,
          );
          await AuthStorage.I.writeUserToCache(AuthBlocFixture.initialUserData);
        },
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          bloc.add(const SignOut(SignOutSource.signOutButton));
        },
        expect: () => [
          isA<AuthAuthenticated>()
              .having(
                (s) => s.authUser,
                'authUser',
                AuthBlocFixture.initialAuthUser,
              )
              .having(
                (s) => s.userData,
                'userData',
                AuthBlocFixture.initialUserData,
              ),
          isA<AuthLoading>(),
          isA<AuthUnauthenticated>(),
        ],
        verify: (bloc) {
          expect(bloc.currentUser, isNull);
          expect(bloc.currentUserData, isNull);

          verify(
            globalProviderContainer.read(authRepositoryProvider).signOut(),
          );
        },
      );
      blocTest<AuthBloc, AuthState>(
        'signing out is tracked with where it was asked from',
        setUp: () async {
          await AuthStorage.I.writeAuthDataToCache(
            AuthBlocFixture.initialAuthUser,
          );
          await AuthStorage.I.writeUserToCache(AuthBlocFixture.initialUserData);
        },
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          bloc.add(const SignOut(SignOutSource.biometricsLockScreen));
        },
        verify: (_) => expect(
          AuthBlocFixture.analytics.trackedEvents
              .whereType<SignOutRequest>()
              .single
              .source,
          SignOutSource.biometricsLockScreen,
        ),
      );
    });

    group('password reset =>', () {
      blocTest<AuthBloc, AuthState>(
        'unauthenticated user',
        build: () => AuthBlocFixture.createAuthBloc(noCachedUser: true),
        act: (bloc) =>
            bloc.add(const SendPasswordResetEmail(email: 'email@example.com')),
        wait: const Duration(milliseconds: 10),
        expect: () => [
          isA<AuthUnauthenticated>(),
          isA<AuthLoading>(),
          isA<AuthUnauthenticated>(),
        ],
        verify: (bloc) {
          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          verify(mockRepo.sendPasswordResetEmail(email: 'email@example.com'));
        },
      );

      blocTest<AuthBloc, AuthState>(
        'authenticated user',
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          bloc.add(const SendPasswordResetEmail(email: 'email@example.com'));
        },
        wait: const Duration(milliseconds: 10),
        expect: () => [
          isA<AuthAuthenticated>()
              .having(
                (s) => s.authUser,
                'authUser',
                AuthBlocFixture.initialAuthUser,
              )
              .having(
                (s) => s.userData,
                'userData',
                AuthBlocFixture.initialUserData,
              ),
          isA<AuthLoading>(),
          isA<AuthAuthenticated>()
              .having(
                (s) => s.authUser,
                'authUser',
                AuthBlocFixture.initialAuthUser,
              )
              .having(
                (s) => s.userData,
                'userData',
                AuthBlocFixture.initialUserData,
              ),
        ],
        verify: (bloc) {
          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          verify(mockRepo.sendPasswordResetEmail(email: 'email@example.com'));
        },
      );
    });

    group('loaded =>', () {
      test(
        'loaded_whenTokenCarriesNoHasuraUserId_settlesWithoutWaiting',
        () async {
          await AuthStorage.I.clearAll();
          await AuthStorage.I.writeAuthDataToCache(
            AuthBlocFixture.unclaimedAuthUser,
          );

          final bloc = AuthBlocFixture.createAuthBloc();
          addTearDown(bloc.close);

          await expectLater(
            bloc.loaded.timeout(const Duration(seconds: 1)),
            completes,
          );
        },
      );
    });
  });
}
