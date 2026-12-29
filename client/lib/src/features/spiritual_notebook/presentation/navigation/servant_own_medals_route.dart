part of 'package:church_admin/src/core/services/router/app_route.dart';

/// The servant's own medals (`coreMedal` opens «My medals»), from «نوتتي» or a
/// push, behind the Core session.
class ServantOwnMedalsRoute extends HomeChildRoute {
  static const String routePath = '/servant_own_medals';

  final String profileId;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [profileId];

  const ServantOwnMedalsRoute({required this.profileId});

  @override
  Widget build(BuildContext context) {
    return CoreSessionGate(
      loadingShape: NotebookSkeletonShape.grid,
      title: Translations.of(context).notebookMedals.ownTitle,
      child: ServantOwnMedalsScreen(profileId: profileId),
    );
  }
}
