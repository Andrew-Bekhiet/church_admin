import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/router/route_guard_inputs.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';

abstract final class RouteGuardInputsFixture {
  /// Inputs for a route that looks at nothing but what is passed: the others
  /// answer nothing.
  static RouteGuardInputs lookingAt(
    AuthBloc authBloc, {
    LocalAuthService? localAuthService,
    FeatureFlagsRepository? featureFlags,
  }) => RouteGuardInputs(
    authBloc: authBloc,
    localAuthService: localAuthService ?? _MockLocalAuthService(),
    featureFlags: featureFlags ?? FakeFeatureFlagsRepo(),
  );
}

class _MockLocalAuthService extends Mock implements LocalAuthService {}
