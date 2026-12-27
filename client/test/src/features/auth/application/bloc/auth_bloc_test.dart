import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/data/repos/firebase_auth_repository.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_attempt_outcome.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_exception.dart';
import 'package:church_admin/src/features/auth/domain/models/sign_out_source.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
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
          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeAuthDataToCache(null);
          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeUserToCache(null);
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
          final functionsMock = AuthBlocFixture.container.read(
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
          final mockRepo = AuthBlocFixture.container.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;

          verifyInOrder([
            mockRepo.signInWithEmailPassword(
              email: 'email',
              password: 'password',
            ),
            AuthBlocFixture.container
                .read(authStorageProvider)
                .saveUserPasswordHash('email', 'password'),
          ]);

          verify(
            AuthBlocFixture.container
                .read(authStorageProvider)
                .writeSessionToCache(
                  AuthBlocFixture.initialAuthUser,
                  AuthBlocFixture.initialUserData,
                ),
          );
        },
      );

      blocTest<AuthBloc, AuthState>(
        'a failed sign in is tracked with why it failed',
        setUp: () {
          final mockRepo = AuthBlocFixture.container.read(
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
            AuthBlocFixture.container
                .read(authStorageProvider)
                .saveUserPasswordHash('email', 'password'),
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
          final mockRepo = AuthBlocFixture.container.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;

          verifyInOrder([
            mockRepo.signUpWithEmailPassword(
              email: 'email',
              password: 'password',
            ),
            AuthBlocFixture.container
                .read(authStorageProvider)
                .saveUserPasswordHash('email', 'password'),
            mockRepo.sendEmailVerification(),
          ]);

          verify(
            AuthBlocFixture.container
                .read(authStorageProvider)
                .writeSessionToCache(
                  AuthBlocFixture.initialAuthUser,
                  AuthBlocFixture.initialUserData,
                ),
          );
        },
      );

      blocTest<AuthBloc, AuthState>(
        'signing out ends the session',
        setUp: () async {
          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeAuthDataToCache(
                AuthBlocFixture.initialAuthUser,
              );
          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeUserToCache(AuthBlocFixture.initialUserData);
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
            AuthBlocFixture.container.read(authRepositoryProvider).signOut(),
          );
        },
      );
      blocTest<AuthBloc, AuthState>(
        'signing out is tracked with where it was asked from',
        setUp: () async {
          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeAuthDataToCache(
                AuthBlocFixture.initialAuthUser,
              );
          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeUserToCache(AuthBlocFixture.initialUserData);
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

    group('loaded =>', () {
      test(
        'loaded_whenTokenCarriesNoHasuraUserId_settlesWithoutWaiting',
        () async {
          await AuthBlocFixture.container.read(authStorageProvider).clearAll();
          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeAuthDataToCache(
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
