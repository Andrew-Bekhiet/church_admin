import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:riverpod/riverpod.dart';

/// What a route looks at to decide whether it may be open.
class RouteGuardInputs {
  static final provider = Provider<RouteGuardInputs>(
    (ref) => RouteGuardInputs(
      authBloc: ref.watch(authBlocProvider),
      localAuthService: ref.watch(localAuthServiceProvider),
      featureFlags: ref.watch(featureFlagsRepoProvider),
    ),
  );

  final AuthBloc authBloc;
  final LocalAuthService localAuthService;
  final FeatureFlagsRepository featureFlags;

  const RouteGuardInputs({
    required this.authBloc,
    required this.localAuthService,
    required this.featureFlags,
  });
}
