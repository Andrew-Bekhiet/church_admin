import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeSignedInAuthRepository extends Fake implements AuthRepository {
  @override
  bool isSignedIn;

  FakeSignedInAuthRepository({required this.isSignedIn});
}
