part of 'package:church_admin/src/core/services/router/app_route.dart';

/// The servant's own medals (`coreMedal` opens «My medals»), behind the Core
/// session.
class ServantOwnMedalsRoute extends HomeChildRoute {
  static const String routePath = '/servant_own_medals';

  final String profileId;
  final String firstName;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [profileId, firstName];

  const ServantOwnMedalsRoute({
    required this.profileId,
    required this.firstName,
  });

  @override
  Widget build(BuildContext context) {
    return CoreSessionGate(
      title: 'أوسمتي',
      child: ServantOwnMedalsScreen(profileId: profileId, firstName: firstName),
    );
  }
}
