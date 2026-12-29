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

    group('user management =>', () {
      blocTest<AuthBloc, AuthState>(
        'send email verification',
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);

          bloc.add(const SendEmailVerification());
          await Future.delayed(Duration.zero);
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
          verify(mockRepo.sendEmailVerification());
        },
      );

      blocTest<AuthBloc, AuthState>(
        'reload user',
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future.delayed(Duration.zero);
          bloc.add(const ReloadUser());
          await Future.delayed(Duration.zero);
        },
        wait: const Duration(seconds: 1),
        expect: () => [
          isA<AuthAuthenticated>()
              .having((s) => s.authUser.idToken, 'idToken', 'idToken')
              .having(
                (s) => s.userData,
                'userData',
                AuthBlocFixture.initialUserData,
              ),
          isA<AuthLoading>(),
          isA<AuthAuthenticated>()
              .having((s) => s.authUser.idToken, 'idToken', 'reloaded')
              .having(
                (s) => s.userData,
                'userData',
                AuthBlocFixture.initialUserData,
              ),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'reloadUser_whenTokenCarriesNoHasuraUserId_onboardsTheInvitee',
        setUp: () async {
          final functionsMock = AuthBlocFixture.container.read(
            functionsServiceProvider,
          ) as MockFunctionsService;
          when(functionsMock.tryClaimAccount()).thenAnswer((_) async => true);

          await AuthBlocFixture.container.read(authStorageProvider).clearAll();
          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeAuthDataToCache(
                AuthBlocFixture.unclaimedAuthUser,
              );

          final mockRepo = AuthBlocFixture.container.read(
            authRepositoryProvider,
          ) as MockFirebaseAuthRepository;

          when(mockRepo.reload()).thenAnswer((_) async {});
        },
        build: AuthBlocFixture.createAuthBloc,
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
              AuthBlocFixture.initialUserData,
            ),
          );
        },
      );

      blocTest<AuthBloc, AuthState>(
        'applyInvitationCode_whenApplyingFails_restoresThePreloadingState',
        setUp: () {
          final mockFunctions = AuthBlocFixture.container.read(
            functionsServiceProvider,
          ) as MockFunctionsService;
          when(
            mockFunctions.applyInvitationCode('INVITE-CODE'),
          ).thenThrow(StateError('invalid invitation code'));
        },
        build: () => AuthBlocFixture.createAuthBloc(noCachedUser: true),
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
          await AuthBlocFixture.container.read(authStorageProvider).clearAll();
          await AuthBlocFixture.container
              .read(authStorageProvider)
              .writeAuthDataToCache(
                AuthBlocFixture.unclaimedAuthUser,
              );

          final mockFunctions = AuthBlocFixture.container.read(
            functionsServiceProvider,
          ) as MockFunctionsService;
          when(mockFunctions.applyInvitationCode('INVITE-CODE')).thenAnswer((
            _,
          ) async {
            AuthBlocFixture.userChangesController.add(
              AuthBlocFixture.initialAuthUser,
            );
            await Future<void>.delayed(Duration.zero);

            throw StateError('invitation already claimed');
          });
        },
        build: AuthBlocFixture.createAuthBloc,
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
            AuthBlocFixture.initialUserData,
          ),
        ),
      );
    });
  });
}
