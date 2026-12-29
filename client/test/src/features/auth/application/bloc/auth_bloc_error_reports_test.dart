import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/domain/models/sign_out_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../../../utils.dart';
import '../../support/auth_bloc_fixture.dart';

void main() {
  group('AuthBloc =>', () {
    setUp(AuthBlocFixture.setUp);
    tearDown(defaultTearDown);

    group('error reports =>', () {
      final failure = StateError('auth backend failed');
      final streamFailureStack = StackTrace.current;

      blocTest<AuthBloc, AuthState>(
        'a failed sign-in reports its error with the stack',
        setUp: () => when(
          AuthBlocFixture.authRepository.signInWithEmailPassword(
            email: 'email',
            password: 'password',
          ),
        ).thenThrow(failure),
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(
            const SignInWithEmailPassword(email: 'email', password: 'password'),
          );
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          AuthBlocFixture.logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed sign-up reports its error with the stack',
        setUp: () => when(
          AuthBlocFixture.authRepository.signUpWithEmailPassword(
            email: 'email',
            password: 'password',
          ),
        ).thenThrow(failure),
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(
            const SignUpWithEmailPassword(email: 'email', password: 'password'),
          );
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          AuthBlocFixture.logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed password reset email reports its error with the stack',
        setUp: () => when(
          AuthBlocFixture.authRepository.sendPasswordResetEmail(email: 'email'),
        ).thenThrow(failure),
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const SendPasswordResetEmail(email: 'email'));
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          AuthBlocFixture.logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed sign-out reports its error with the stack',
        setUp: () =>
            when(AuthBlocFixture.authRepository.signOut()).thenThrow(failure),
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const SignOut(SignOutSource.signOutButton));
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          AuthBlocFixture.logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed user reload reports its error with the stack',
        setUp: () =>
            when(AuthBlocFixture.authRepository.reload()).thenThrow(failure),
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ReloadUser());
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          AuthBlocFixture.logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed invitation code reports its error with the stack',
        setUp: () => when(
          AuthBlocFixture.functions.applyInvitationCode('INVITE-CODE'),
        ).thenThrow(failure),
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const ApplyInvitationCode('INVITE-CODE'));
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          AuthBlocFixture.logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failed verification email resend reports its error with the stack',
        setUp: () =>
            when(AuthBlocFixture.authRepository.sendEmailVerification())
                .thenThrow(failure),
        build: AuthBlocFixture.createAuthBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);
          bloc.add(const SendEmailVerification());
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          AuthBlocFixture.logging.reportedExceptions.single,
          isA<LogRecord>()
              .having((r) => r.error, 'error', failure)
              .having((r) => r.stackTrace, 'stackTrace', isNotNull),
        ),
      );

      blocTest<AuthBloc, AuthState>(
        'a failing user stream reports its error with the stack',
        build: AuthBlocFixture.createAuthBloc,
        act: (_) async {
          await Future<void>.delayed(Duration.zero);
          AuthBlocFixture.userChangesController.addError(
            failure,
            streamFailureStack,
          );
        },
        wait: const Duration(milliseconds: 100),
        verify: (_) => expect(
          AuthBlocFixture.logging.reportedExceptions.single,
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
  });
}
