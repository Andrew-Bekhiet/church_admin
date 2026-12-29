import 'package:church_admin/src/core/services/router/route_guard_inputs.dart';

abstract interface class ExitAwareRoute {
  void onExit(RouteGuardInputs inputs);
}
