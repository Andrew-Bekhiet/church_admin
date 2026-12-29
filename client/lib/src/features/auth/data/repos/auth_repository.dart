import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';

abstract interface class AuthRepository {
  bool get isSignedIn;

  String? get currentUserEmail;

  Stream<AuthUser?> get userChanges;

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  });

  Future<void> signUpWithEmailPassword({
    required String email,
    required String password,
  });

  Future<void> reauthWithEmailPassword({
    required String email,
    required String password,
  });

  Future<void> sendEmailVerification();

  Future<void> sendPasswordResetEmail({required String email});

  Future<void> reload();

  Future<void> refreshToken();

  Future<void> signOut();

  Future<void> dispose();
}
