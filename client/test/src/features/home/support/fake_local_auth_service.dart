import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeLocalAuthService extends Fake implements LocalAuthService {
  @override
  bool shouldAuthenticate = false;

  @override
  void scheduleReauth() => shouldAuthenticate = true;
}
