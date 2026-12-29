part of 'package:church_admin/src/core/services/router/app_route.dart';

class ServantMemberMedalsRoute extends HomeChildRoute {
  static const String routePath = '/servant_member_medals';

  final String title;
  final MedalCollection medals;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [title, medals];

  const ServantMemberMedalsRoute({required this.title, required this.medals});

  @override
  Widget build(BuildContext context) {
    return ServantMemberMedalsScreen(title: title, medals: medals);
  }
}
