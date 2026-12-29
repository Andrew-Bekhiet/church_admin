part of 'package:church_admin/src/core/services/router/app_route.dart';

/// The servant's own rule (`coreRuleChanged` opens «My rule»), behind the Core
/// session.
class ServantOwnRuleRoute extends HomeChildRoute {
  static const String routePath = '/servant_own_rule';

  final String profileId;
  final String displayName;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [profileId, displayName];

  const ServantOwnRuleRoute({
    required this.profileId,
    required this.displayName,
  });

  @override
  Widget build(BuildContext context) {
    return CoreSessionGate(
      loadingShape: NotebookSkeletonShape.rule,
      title: Translations.of(context).notebookRules.ownRule.title,
      child: ServantOwnRuleScreen(
        profileId: profileId,
        displayName: displayName,
      ),
    );
  }
}
