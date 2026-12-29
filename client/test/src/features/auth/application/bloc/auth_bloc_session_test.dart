import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_exception.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../../../utils.dart';
import '../../support/auth_bloc_fixture.dart';
import 'auth_bloc_test.mocks.dart';

void main() {
  group('AuthBloc =>', () {
    setUp(AuthBlocFixture.setUp);
    tearDown(defaultTearDown);

    group('session ending =>', () {
      blocTest<AuthBloc, AuthState>(
        'a session ended remotely ends the session',
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          AuthBlocFixture.userChangesController.add(null);
        },
        expect: () => [
          isA<AuthAuthenticated>(),
          isA<AuthUnauthenticated>(),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'a session revoked on the server is signed out once its token expires',
        setUp: () async {
          await AuthBlocFixture.cacheExpiredAuthUser();

          final mockRepo = AuthBlocFixture.container.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          when(mockRepo.refreshToken()).thenAnswer(
            (_) async => throw const SessionRevokedException(null, null),
          );
        },
        build: AuthBlocFixture.createAuthBloc,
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
          await AuthBlocFixture.cacheExpiredAuthUser();

          final mockRepo = AuthBlocFixture.container.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          when(mockRepo.refreshToken()).thenAnswer(
            (_) async => throw const AuthNetworkException(null, null),
          );
        },
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          AuthBlocFixture.connectivityController
            ..add(false)
            ..add(true);
        },
        expect: () => [isA<AuthAuthenticated>()],
      );

      blocTest<AuthBloc, AuthState>(
        'a session with a fresh token stays signed in when the app reconnects',
        setUp: () {
          final mockRepo = AuthBlocFixture.container.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          when(mockRepo.refreshToken()).thenAnswer(
            (_) async => throw const SessionRevokedException(null, null),
          );
        },
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          AuthBlocFixture.connectivityController
            ..add(false)
            ..add(true);
        },
        expect: () => [isA<AuthAuthenticated>()],
      );
    });

    group('token management =>', () {
      blocTest<AuthBloc, AuthState>(
        'refresh token when the app reconnects',
        setUp: () async {
          AuthBlocFixture.connectivityController.add(false);

          final oldUser = AuthBlocFixture.initialAuthUser;
          addTearDown(() => AuthBlocFixture.initialAuthUser = oldUser);

          AuthBlocFixture.initialAuthUser = AuthBlocFixture.initialAuthUser
              .copyWith(
                idToken: 'stale-token',
                claims: {
                  ...AuthBlocFixture.initialAuthUser.claims,
                  'exp': 0,
                },
              );

          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeAuthDataToCache(
                AuthBlocFixture.initialAuthUser,
              );
        },
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);

          AuthBlocFixture.initialAuthUser = AuthBlocFixture.initialAuthUser
              .copyWith(
                idToken: 'refreshed',
                claims: {
                  ...AuthBlocFixture.initialAuthUser.claims,
                  'exp': AuthBlocFixture.farFutureTokenExpiry,
                },
              );
          AuthBlocFixture.connectivityController.add(true);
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

      final now = DateTime.utc(2026, 12, 7);
      blocTest<AuthBloc, AuthState>(
        'refresh token automatically when expiry time is reached',
        setUp: () async {
          final oldUser = AuthBlocFixture.initialAuthUser;
          addTearDown(() => AuthBlocFixture.initialAuthUser = oldUser);

          AuthBlocFixture.initialAuthUser = AuthBlocFixture.initialAuthUser
              .copyWith(
                idToken: 'initial-token',
                claims: {
                  ...AuthBlocFixture.initialAuthUser.claims,
                  'exp':
                      now
                          .add(const Duration(seconds: 1))
                          .millisecondsSinceEpoch ~/
                      1000,
                },
              );

          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeAuthDataToCache(
                AuthBlocFixture.initialAuthUser,
              );
        },
        build: () =>
            withClock(Clock.fixed(now), AuthBlocFixture.createAuthBloc),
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
          final mockRepo = AuthBlocFixture.container.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;
          verify(mockRepo.refreshToken()).called(1);
        },
      );
    });
  });
}
