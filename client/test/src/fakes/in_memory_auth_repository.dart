import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_exception.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rxdart/rxdart.dart';

/// Accounts and the mails sent to them, as the sign-in server keeps them.
class InMemoryAuthRepository extends Fake implements AuthRepository {
  final Map<String, String> passwordsByEmail;
  final Set<String> emailsConfirmedInTheInbox = {};
  final List<String> passwordResetsSentTo = [];
  final List<String> verificationsSentTo = [];

  final BehaviorSubject<AuthUser?> _signedIn;

  @override
  Stream<AuthUser?> get userChanges => _signedIn.stream;

  String get _signedInEmail =>
      _signedIn.value?.email ?? (throw StateError('Nobody is signed in'));

  InMemoryAuthRepository({
    this.passwordsByEmail = const {},
    String? signedInEmail,
  }) : _signedIn = BehaviorSubject.seeded(null) {
    if (signedInEmail != null) _signInAs(signedInEmail);
  }

  @override
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (passwordsByEmail[email] != password) {
      throw const IncorrectCredentialsException(null, null);
    }
    _signInAs(email);
  }

  @override
  Future<void> signUpWithEmailPassword({
    required String email,
    required String password,
  }) async {
    passwordsByEmail[email] = password;
    _signInAs(email);
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async =>
      passwordResetsSentTo.add(email);

  @override
  Future<void> sendEmailVerification() async =>
      verificationsSentTo.add(_signedInEmail);

  @override
  Future<void> reload() async => _signInAs(_signedInEmail);

  void _signInAs(String email) => _signedIn.add(
    AuthUser(
      uid: 'uid-of-$email',
      email: email,
      emailVerified: emailsConfirmedInTheInbox.contains(email),
      idToken: 'token',
      claims: {'exp': DateTime.utc(2100).millisecondsSinceEpoch ~/ 1000},
    ),
  );

  @override
  Future<void> dispose() => _signedIn.close();
}
