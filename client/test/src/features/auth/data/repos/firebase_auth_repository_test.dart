import 'package:church_admin/src/features/auth/data/repos/firebase_auth_repository.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_exception.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseAuth extends Mock implements firebase_auth.FirebaseAuth {}

class _MockFirebaseUser extends Mock implements firebase_auth.User {}

class _MockIdTokenResult extends Mock implements firebase_auth.IdTokenResult {}

void main() {
  late _MockFirebaseAuth firebaseAuth;
  late FirebaseAuthRepository repository;
  late Future<void> Function() workBeforeSignOut;
  late bool isSignedIn;

  void signUpFailsWith(String code) {
    when(
      () => firebaseAuth.createUserWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(firebase_auth.FirebaseAuthException(code: code));
  }

  void signInFailsWith(String code) {
    when(
      () => firebaseAuth.signInWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(firebase_auth.FirebaseAuthException(code: code));
  }

  Future<void> signIn() => repository.signInWithEmailPassword(
    email: 'user@example.com',
    password: 'password',
  );

  Future<void> signUp() => repository.signUpWithEmailPassword(
    email: 'new@example.com',
    password: 'password',
  );

  setUp(() {
    firebaseAuth = _MockFirebaseAuth();
    workBeforeSignOut = () async {};
    repository = FirebaseAuthRepository(
      auth: firebaseAuth,
      beforeSignOut: () => workBeforeSignOut(),
    );
    isSignedIn = true;
    when(
      () => firebaseAuth.currentUser,
    ).thenAnswer((_) => isSignedIn ? _MockFirebaseUser() : null);
    when(firebaseAuth.signOut).thenAnswer((_) async => isSignedIn = false);
  });

  test('signing out lets the work before it finish while the user is still '
      'signed in', () async {
    bool? signedInDuringTheWork;
    workBeforeSignOut = () async =>
        signedInDuringTheWork = repository.isSignedIn;

    await repository.signOut();

    expect((signedInDuringTheWork, repository.isSignedIn), (true, false));
  });

  test('signing out still signs out when the work before it fails', () async {
    workBeforeSignOut = () async => throw StateError('Core out of reach');

    await expectLater(repository.signOut(), throwsStateError);
    expect(repository.isSignedIn, isFalse);
  });

  test(
    'a sign-up rejected by the server is reported as an unknown failure, not as an existing account',
    () async {
      signUpFailsWith('internal-error');

      await expectLater(signUp(), throwsA(isA<UnknownAuthException>()));
    },
  );

  final signUpFailures = {
    'email-already-in-use': isA<EmailAlreadyInUseException>(),
    'weak-password': isA<WeakPasswordException>(),
    'too-many-requests': isA<TooManyAttemptsException>(),
    'network-request-failed': isA<AuthNetworkException>(),
  };

  for (final MapEntry(key: code, value: failure) in signUpFailures.entries) {
    test('a sign-up failing with $code is reported by its cause', () async {
      signUpFailsWith(code);

      await expectLater(signUp(), throwsA(failure));
    });
  }

  final signInFailures = {
    'invalid-credential': isA<IncorrectCredentialsException>(),
    'user-not-found': isA<IncorrectCredentialsException>(),
    'wrong-password': isA<IncorrectCredentialsException>(),
    'user-disabled': isA<UnknownAuthException>(),
    'too-many-requests': isA<TooManyAttemptsException>(),
    'network-request-failed': isA<AuthNetworkException>(),
  };

  for (final MapEntry(key: code, value: failure) in signInFailures.entries) {
    test('a sign-in failing with $code is reported by its cause', () async {
      signInFailsWith(code);

      await expectLater(signIn(), throwsA(failure));
    });
  }

  final incompleteSessions = {
    'no email': (email: null, token: 'token', claims: <String, dynamic>{}),
    'no ID token': (
      email: 'user@example.com',
      token: null,
      claims: <String, dynamic>{},
    ),
    'no claims': (email: 'user@example.com', token: 'token', claims: null),
  };

  for (final MapEntry(key: missing, value: session)
      in incompleteSessions.entries) {
    test('a session with $missing is a failure, not a signed-in or a '
        'signed-out user', () async {
      final idToken = _MockIdTokenResult();
      when(() => idToken.token).thenReturn(session.token);
      when(() => idToken.claims).thenReturn(session.claims);
      final user = _MockFirebaseUser();
      when(() => user.uid).thenReturn('uid');
      when(() => user.email).thenReturn(session.email);
      when(() => user.emailVerified).thenReturn(true);
      when(user.getIdTokenResult).thenAnswer((_) async => idToken);
      when(firebaseAuth.userChanges).thenAnswer((_) => Stream.value(user));

      await expectLater(
        repository.userChanges,
        emitsInOrder([emitsError(isA<StateError>()), emitsDone]),
      );
    });
  }

  const revokedSessionCodes = [
    'user-token-expired',
    'invalid-user-token',
    'user-disabled',
    'user-not-found',
  ];

  for (final code in revokedSessionCodes) {
    test(
      'refreshing a session revoked on the server with $code reports it as revoked',
      () async {
        final user = _MockFirebaseUser();
        when(() => firebaseAuth.currentUser).thenReturn(user);
        when(
          () => user.getIdToken(true),
        ).thenThrow(firebase_auth.FirebaseAuthException(code: code));

        await expectLater(
          repository.refreshToken(),
          throwsA(isA<SessionRevokedException>()),
        );
      },
    );
  }
}
