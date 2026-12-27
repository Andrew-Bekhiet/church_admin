import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../utils.dart';
import 'auth_bloc_test.mocks.dart';

final initialUserData = User(
  uid: 'uid',
  name: 'Display Name',
  person: Person(id: 'id', name: 'name'),
  permissions: const PermissionsSet.fromSet({
    UserPermission.approved,
    UserPermission.manageAllUsers,
    UserPermission.readAllData,
    UserPermission.writeAllData,
    UserPermission.recordAllAttendance,
    UserPermission.recoverDeleted,
    UserPermission.exportAllData,
  }),
  photoUpdatedAt: DateTime.now(),
  lastEdit: LastRecordedByInfo(
    time: DateTime.now(),
    recordedBy: 'recordedBy',
  ),
);

final unclaimedAuthUser = AuthUser(
  uid: 'uid',
  email: 'email',
  emailVerified: true,
  idToken: 'idToken',
  claims: {
    'exp':
        DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
        1000,
  },
);

AuthUser initialAuthUser = AuthUser(
  uid: 'uid',
  email: 'email',
  emailVerified: true,
  idToken: 'idToken',
  claims: {
    'x-hasura-user-id': 'hasura-user-id',
    'exp':
        DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
        1000,
  },
);

late StreamController<AuthUser?> userChangesController;
late BehaviorSubject<bool> connectivityController;
late RecordingAnalyticsProvider analytics;
late FakeLoggingService logging;

MockFirebaseAuthRepository get _authRepository =>
    globalProviderContainer.read(authRepositoryProvider)
        as MockFirebaseAuthRepository;

MockFunctionsService get _functions =>
    globalProviderContainer.read(functionsServiceProvider)
        as MockFunctionsService;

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
    setUp(_setUp);
    tearDown(defaultTearDown);

    group('initialization =>', () {
      blocTest<AuthBloc, AuthState>(
        'not logged in',
        setUp: () async {
          await AuthStorage.I.writeAuthDataToCache(null);
          await AuthStorage.I.writeUserToCache(null);
        },
        build: _createAuthBloc,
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
        build: _createAuthBloc,
        expect: () => [
          isA<AuthAuthenticated>()
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', initialUserData),
        ],
        verify: (bloc) {
          expect(bloc.currentUser, initialAuthUser);
          expect(bloc.currentUserData, initialUserData);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'no cached user',
        build: () => _createAuthBloc(noCachedUser: true),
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
        build: () => _createAuthBloc(noCachedUser: true),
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
            initialUserData,
          ),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'sign in with email and password',
        build: () => _createAuthBloc(noCachedUser: true),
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
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', isNull),
          isA<AuthAuthenticated>()
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', initialUserData),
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
            AuthStorage.I.writeSessionToCache(initialAuthUser, initialUserData),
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
        build: () => _createAuthBloc(noCachedUser: true),
        act: (bloc) => bloc.add(
          const SignInWithEmailPassword(email: 'email', password: 'wrong'),
        ),
        verify: (_) => expect(
          analytics.trackedEvents.single,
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
        build: () => _createAuthBloc(noCachedUser: true),
        act: (bloc) => bloc.add(
          const SignInWithEmailPassword(
            email: 'email',
            password: 'password',
          ),
        ),
        verify: (_) => expect(
          analytics.trackedEvents.whereType<SignInSubmit>().single.outcome,
          isA<AuthAttemptSucceeded>(),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'sign up with email and password',
        setUp: () {
          final oldUser = initialAuthUser;
          initialAuthUser = initialAuthUser.copyWith(emailVerified: false);

          addTearDown(() => initialAuthUser = oldUser);
        },
        build: () => _createAuthBloc(noCachedUser: true),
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
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', isNull),
          isA<AuthAuthenticated>()
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', initialUserData),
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
            AuthStorage.I.writeSessionToCache(initialAuthUser, initialUserData),
          );
        },
      );

      blocTest<AuthBloc, AuthState>(
        'signing out ends the session',
        setUp: () async {
          await AuthStorage.I.writeAuthDataToCache(initialAuthUser);
          await AuthStorage.I.writeUserToCache(initialUserData);
        },
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          bloc.add(const SignOut(SignOutSource.signOutButton));
        },
        expect: () => [
          isA<AuthAuthenticated>()
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', initialUserData),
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
          await AuthStorage.I.writeAuthDataToCache(initialAuthUser);
          await AuthStorage.I.writeUserToCache(initialUserData);
        },
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          bloc.add(const SignOut(SignOutSource.biometricsLockScreen));
        },
        verify: (_) => expect(
          analytics.trackedEvents.whereType<SignOutRequest>().single.source,
          SignOutSource.biometricsLockScreen,
        ),
      );
    });

    group('session ending =>', () {
      blocTest<AuthBloc, AuthState>(
        'a session ended remotely ends the session',
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          userChangesController.add(null);
        },
        expect: () => [
          isA<AuthAuthenticated>(),
          isA<AuthUnauthenticated>(),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'a session revoked on the server is signed out once its token expires',
        setUp: () async {
          await _cacheExpiredAuthUser();

          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          when(mockRepo.refreshToken()).thenAnswer(
            (_) async => throw const SessionRevokedException(null, null),
          );
        },
        build: _createAuthBloc,
        wait: Duration.zero,
        expect: () => [
          isA<AuthAuthenticated>(),
          isA<AuthLoading>(),
          isA<AuthUnauthenticated>(),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'failing to reach the server while checking the session keeps the user signed in',
        setUp: () async {
          await _cacheExpiredAuthUser();

          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          when(mockRepo.refreshToken()).thenAnswer(
            (_) async => throw const AuthNetworkException(null, null),
          );
        },
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          connectivityController
            ..add(false)
            ..add(true);
        },
        expect: () => [isA<AuthAuthenticated>()],
      );

      blocTest<AuthBloc, AuthState>(
        'a session with a fresh token stays signed in when the app reconnects',
        setUp: () {
          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          when(mockRepo.refreshToken()).thenAnswer(
            (_) async => throw const SessionRevokedException(null, null),
          );
        },
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          connectivityController
            ..add(false)
            ..add(true);
        },
        expect: () => [isA<AuthAuthenticated>()],
      );
    });

    group('password reset =>', () {
      blocTest<AuthBloc, AuthState>(
        'unauthenticated user',
        build: () => _createAuthBloc(noCachedUser: true),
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
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          bloc.add(const SendPasswordResetEmail(email: 'email@example.com'));
        },
        wait: const Duration(milliseconds: 10),
        expect: () => [
          isA<AuthAuthenticated>()
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', initialUserData),
          isA<AuthLoading>(),
          isA<AuthAuthenticated>()
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', initialUserData),
        ],
        verify: (bloc) {
          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          verify(mockRepo.sendPasswordResetEmail(email: 'email@example.com'));
        },
      );
    });

    group('token management =>', () {
      blocTest<AuthBloc, AuthState>(
        'refresh token when the app reconnects',
        setUp: () async {
          connectivityController.add(false);

          final oldUser = initialAuthUser;
          addTearDown(() => initialAuthUser = oldUser);

          initialAuthUser = initialAuthUser.copyWith(
            idToken: 'stale-token',
            claims: {
              ...initialAuthUser.claims,
              'exp': 0,
            },
          );

          await AuthStorage.I.writeAuthDataToCache(initialAuthUser);
        },
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);

          initialAuthUser = initialAuthUser.copyWith(
            idToken: 'refreshed',
            claims: {
              ...initialAuthUser.claims,
              'exp':
                  DateTime.now()
                      .add(const Duration(hours: 1))
                      .millisecondsSinceEpoch ~/
                  1000,
            },
          );
          connectivityController.add(true);
        },
        expect: () => [
          isA<AuthAuthenticated>().having(
            (s) => s.authUser.idToken,
            'idToken',
            'stale-token',
          ),
          isA<AuthAuthenticated>().having(
            (s) => s.authUser.idToken,
            'idToken',
            'refreshed',
          ),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'refresh token automatically when expiry time is reached',
        setUp: () async {
          final oldUser = initialAuthUser;
          addTearDown(() => initialAuthUser = oldUser);

          initialAuthUser = initialAuthUser.copyWith(
            idToken: 'initial-token',
            claims: {
              ...initialAuthUser.claims,
              'exp':
                  DateTime.now()
                      .add(const Duration(seconds: 2))
                      .millisecondsSinceEpoch ~/
                  1000,
            },
          );

          await AuthStorage.I.writeAuthDataToCache(initialAuthUser);
        },
        build: _createAuthBloc,
        wait: const Duration(seconds: 2),
        expect: () => [
          isA<AuthAuthenticated>().having(
            (s) => s.authUser.idToken,
            'idToken',
            'initial-token',
          ),
          isA<AuthAuthenticated>().having(
            (s) => s.authUser.idToken,
            'idToken',
            'refreshed',
          ),
        ],
        verify: (bloc) {
          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          verify(mockRepo.refreshToken()).called(1);
        },
      );
    });

    group('user management =>', () {
      blocTest<AuthBloc, AuthState>(
        'send email verification',
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);

          bloc.add(const SendEmailVerification());
          await Future.delayed(Duration.zero);
        },
        expect: () => [
          isA<AuthAuthenticated>()
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', initialUserData),
          isA<AuthLoading>(),
          isA<AuthAuthenticated>()
              .having((s) => s.authUser, 'authUser', initialAuthUser)
              .having((s) => s.userData, 'userData', initialUserData),
        ],
        verify: (bloc) {
          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          verify(mockRepo.sendEmailVerification());
        },
      );

      blocTest<AuthBloc, AuthState>(
        'reload user',
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          bloc.add(const ReloadUser());
          await Future.delayed(Duration.zero);
        },
        wait: const Duration(seconds: 1),
        expect: () => [
          isA<AuthAuthenticated>()
              .having((s) => s.authUser.idToken, 'idToken', 'idToken')
              .having((s) => s.userData, 'userData', initialUserData),
          isA<AuthLoading>(),
          isA<AuthAuthenticated>()
              .having((s) => s.authUser.idToken, 'idToken', 'reloaded')
              .having((s) => s.userData, 'userData', initialUserData),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'reloadUser_whenTokenCarriesNoHasuraUserId_onboardsTheInvitee',
        setUp: () async {
          final functionsMock = globalProviderContainer.read(
            functionsServiceProvider,
          ) as MockFunctionsService;
          when(functionsMock.tryClaimAccount()).thenAnswer((_) async => true);

          await AuthStorage.I.clearAll();
          await AuthStorage.I.writeAuthDataToCache(unclaimedAuthUser);

          final mockRepo = globalProviderContainer.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;

          when(mockRepo.reload()).thenAnswer((_) async {});
        },
        build: _createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          bloc.add(const ReloadUser());
          await Future.delayed(Duration.zero);
        },
        wait: const Duration(seconds: 1),
        verify: (bloc) {
          expect(
            bloc.state.unwrapped,
            isA<AuthAuthenticated>().having(
              (s) => s.userData,
              'userData',
              initialUserData,
            ),
          );
        },
      );

      blocTest<AuthBloc, AuthState>(
        'applyInvitationCode_whenApplyingFails_restoresThePreloadingState',
        setUp: () {
          final mockFunctions = globalProviderContainer.read(
            functionsServiceProvider,
          ) as MockFunctionsService;
          when(
            mockFunctions.applyInvitationCode('INVITE-CODE'),
          ).thenThrow(StateError('invalid invitation code'));
        },
        build: () => _createAuthBloc(noCachedUser: true),
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ApplyInvitationCode('INVITE-CODE'));
        },
        wait: const Duration(milliseconds: 100),
        expect: () => [
          isA<AuthUnauthenticated>(),
          isA<AuthLoading>().having(
            (state) => state.previousState,
            'previousState',
            isA<AuthUnauthenticated>(),
          ),
          isA<AuthExceptionState>().having(
            (state) => state.previousState,
            'previousState',
            isA<AuthUnauthenticated>(),
          ),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'an invitee whose account is claimed by email while their code fails '
        'stays approved',
        setUp: () async {
          await AuthStorage.I.clearAll();
          await AuthStorage.I.writeAuthDataToCache(unclaimedAuthUser);

          final mockFunctions = globalProviderContainer.read(
            functionsServiceProvider,
          ) as MockFunctionsService;
          when(mockFunctions.applyInvitationCode('INVITE-CODE')).thenAnswer((
            _,
          ) async {
            userChangesController.add(initialAuthUser);
            await Future<void>.delayed(Duration.zero);

            throw StateError('invitation already claimed');
          });
        },
        build: _createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ApplyInvitationCode('INVITE-CODE'));
        },
        wait: const Duration(milliseconds: 100),
        verify: (bloc) => expect(
          bloc.state.unwrapped,
          isA<AuthAuthenticated>().having(
            (state) => state.userData,
            'userData',
            initialUserData,
          ),
        ),
      );
    });

    group('error reports =>', () {
      final failure = StateError('auth backend failed');
      final streamFailureStack = StackTrace.current;

      blocTest<AuthBloc, AuthState>(
        'a failed sign-in reports its error with the stack',
        setUp: () => when(
          _authRepository.signInWithEmailPassword(
            email: 'email',
            password: 'password',
          ),
        ).thenThrow(failure),
        build: _createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(
            const SignInWithEmailPassword(email: 'email', password: 'password'),
          );
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed sign-up reports its error with the stack',
        setUp: () => when(
          _authRepository.signUpWithEmailPassword(
            email: 'email',
            password: 'password',
          ),
        ).thenThrow(failure),
        build: _createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(
            const SignUpWithEmailPassword(email: 'email', password: 'password'),
          );
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed password reset email reports its error with the stack',
        setUp: () => when(
          _authRepository.sendPasswordResetEmail(email: 'email'),
        ).thenThrow(failure),
        build: _createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const SendPasswordResetEmail(email: 'email'));
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed sign-out reports its error with the stack',
        setUp: () => when(_authRepository.signOut()).thenThrow(failure),
        build: _createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const SignOut(SignOutSource.signOutButton));
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed user reload reports its error with the stack',
        setUp: () => when(_authRepository.reload()).thenThrow(failure),
        build: _createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ReloadUser());
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed invitation code reports its error with the stack',
        setUp: () => when(
          _functions.applyInvitationCode('INVITE-CODE'),
        ).thenThrow(failure),
        build: _createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ApplyInvitationCode('INVITE-CODE'));
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed verification email resend reports its error with the stack',
        setUp: () =>
            when(_authRepository.sendEmailVerification()).thenThrow(failure),
        build: _createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const SendEmailVerification());
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failing user stream reports its error with the stack',
        build: _createAuthBloc,
        act: (_) async {
          await Future<void>.delayed(Duration.zero);
          userChangesController.addError(failure, streamFailureStack);
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having(
                (r) => r.stackTrace,
                'stackTrace',
                same(streamFailureStack),
              ),
        ),
      );
    });

    group('loaded =>', () {
      test(
        'loaded_whenTokenCarriesNoHasuraUserId_settlesWithoutWaiting',
        () async {
          await AuthStorage.I.clearAll();
          await AuthStorage.I.writeAuthDataToCache(unclaimedAuthUser);

          final bloc = _createAuthBloc();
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

Future<void> _setUp() async {
  analytics = RecordingAnalyticsProvider();
  logging = FakeLoggingService();

  final overrides = [
    await _setUpMockConnectivity(),
    await _setUpMockAuthRepository(),
    await _setUpMockDatabaseService(),
    await _setUpMockAuthStorage(),
    await _setUpMockFunctionsService(),
  ];

  initGlobalProviderContainer(overrides);
}

Future<Override> _setUpMockFunctionsService() async {
  final mock = MockFunctionsService();

  when(mock.tryClaimAccount()).thenAnswer((_) async => false);

  return functionsServiceProvider.overrideWithValue(mock);
}

Future<Override> _setUpMockConnectivity() async {
  final mock = MockConnectivityService();

  when(mock.isConnected()).thenAnswer((_) async => true);
  connectivityController = BehaviorSubject.seeded(true);
  final connectivityStream = connectivityController.stream;
  when(mock.connectivityStream).thenAnswer((_) => connectivityStream);
  addTearDown(() async => connectivityController.close());

  return connectivityServiceProvider.overrideWithValue(mock);
}

Future<void> _cacheExpiredAuthUser() async {
  final oldUser = initialAuthUser;
  addTearDown(() => initialAuthUser = oldUser);

  initialAuthUser = initialAuthUser.copyWith(
    claims: {...initialAuthUser.claims, 'exp': 0},
  );

  await AuthStorage.I.writeAuthDataToCache(initialAuthUser);
}

Future<Override> _setUpMockAuthStorage() async {
  final mock = MockAuthStorage();

  User? user = initialUserData;
  AuthUser? authUser = initialAuthUser;
  String? passwordHash = 'passwordHash';

  when(mock.clearAll()).thenAnswer((_) async {
    user = null;
    authUser = null;
    passwordHash = null;

    return;
  });
  when(
    mock.writeAuthDataToCache(captureAny),
  ).thenAnswer((i) async => authUser = i.positionalArguments[0]);
  when(
    mock.writeUserToCache(captureAny),
  ).thenAnswer((i) async => user = i.positionalArguments[0]);
  when(mock.writeSessionToCache(captureAny, captureAny)).thenAnswer((i) async {
    authUser = i.positionalArguments[0];
    user = i.positionalArguments[1];
  });
  when(mock.saveUserPasswordHash(captureAny, captureAny)).thenAnswer(
    (i) async => passwordHash =
        '${i.positionalArguments[0]}-hash-${i.positionalArguments[1]}',
  );
  when(mock.getAuthDataFromCache()).thenAnswer((_) async => authUser);
  when(mock.getUserFromCache()).thenAnswer((_) async => user);
  when(mock.getPasswordHash()).thenAnswer((_) async => passwordHash);

  return authStorageProvider.overrideWithValue(mock);
}

Future<Override> _setUpMockAuthRepository() async {
  userChangesController = StreamController<AuthUser?>.broadcast(sync: true);
  final controller = userChangesController;

  final mock = MockFirebaseAuthRepository();

  when(
    mock.signInWithEmailPassword(email: 'email', password: 'password'),
  ).thenAnswer((_) async => controller.add(initialAuthUser));
  when(
    mock.signUpWithEmailPassword(email: 'email', password: 'password'),
  ).thenAnswer((_) async => controller.add(initialAuthUser));

  when(mock.signOut()).thenAnswer((_) async => controller.add(null));
  when(mock.refreshToken()).thenAnswer(
    (_) async => controller.add(
      initialAuthUser.copyWith(
        idToken: 'refreshed',
        claims: {
          ...initialAuthUser.claims,
          'exp':
              DateTime.now()
                  .add(const Duration(hours: 1))
                  .millisecondsSinceEpoch ~/
              1000,
        },
      ),
    ),
  );
  when(mock.reload()).thenAnswer(
    (_) async => controller.add(initialAuthUser.copyWith(idToken: 'reloaded')),
  );

  when(mock.userChanges).thenAnswer((_) => controller.stream);

  when(mock.dispose()).thenAnswer((_) => userChangesController.close());

  return authRepositoryProvider.overrideWithValue(mock);
}

Future<Override> _setUpMockDatabaseService() async {
  final mock = MockDatabaseService();
  final mockUsersDAO = MockUsersDAO();

  when(mock.users).thenReturn(mockUsersDAO);
  when(
    mockUsersDAO.streamSingleById(
      id: initialAuthUser.claims['x-hasura-user-id'],
      fullData: true,
    ),
  ).thenAnswer((_) => Stream.value(initialUserData));

  return databaseServiceProvider.overrideWithValue(mock);
}

AuthBloc _createAuthBloc({
  bool noCachedUser = false,
  bool enableAccountClaimingByEmail = true,
}) {
  return AuthBloc(
    connectivityStream: globalProviderContainer
        .read(connectivityServiceProvider)
        .connectivityStream,
    authRepository: globalProviderContainer.read(authRepositoryProvider),
    databaseService: globalProviderContainer.read(databaseServiceProvider),
    authStorage: globalProviderContainer.read(authStorageProvider),
    functionsService: globalProviderContainer.read(functionsServiceProvider),
    featureFlagsRepository: FakeFeatureFlagsRepo(
      enableAccountClaimingByEmail: enableAccountClaimingByEmail,
    ),
    analyticsService: AnalyticsService([analytics], logging),
    loggingService: logging,
    loadCachedUser: !noCachedUser,
  );
}
