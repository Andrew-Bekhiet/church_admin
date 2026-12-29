import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository extends Fake implements AuthRepository {
  @override
  bool isSignedIn = true;

  @override
  Future<void> signOut() async => isSignedIn = false;
}
