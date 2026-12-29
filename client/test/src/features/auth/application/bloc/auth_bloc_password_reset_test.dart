import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../../../utils.dart';
import '../../support/auth_bloc_fixture.dart';
import 'auth_bloc_test.mocks.dart';

void main() {
  group('AuthBloc =>', () {
    setUp(AuthBlocFixture.setUp);
    tearDown(defaultTearDown);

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
  });
}
