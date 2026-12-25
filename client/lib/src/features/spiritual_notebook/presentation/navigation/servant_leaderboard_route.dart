part of 'package:church_admin/src/core/services/router/app_route.dart';

class ServantLeaderboardRoute extends HomeChildRoute {
  static const String routePath = '/servant_leaderboard';

  final CoreCohort cohort;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {'cohort_kind': cohort.kind.name};

  @override
  List<Object?> get props => [cohort];

  const ServantLeaderboardRoute({required this.cohort});

  @override
  Widget build(BuildContext context) {
    return ServantLeaderboardScreen(
      cohort: cohort,
      onFeatureDisabled: () {
        final router = context.router<AppRoute>();
        if (router.stack.last == this) {
          unawaited(router.pop(ServantLeaderboardOutcome.featureDisabled));
        }
      },
    );
  }
}
