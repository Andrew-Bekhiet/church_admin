import 'package:church_admin/src/core/services/launcher_service.dart';

class FakeLauncherService extends LauncherService {
  @override
  Future<bool> launchCall(String fomattedPhone) async => true;
}
