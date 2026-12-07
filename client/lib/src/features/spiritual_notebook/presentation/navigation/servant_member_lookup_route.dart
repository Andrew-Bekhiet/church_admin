part of 'package:church_admin/src/core/services/router/app_route.dart';

/// A person's notebook page opened from outside a cohort list: it finds the
/// cohort the servant follows him in first.
class ServantMemberLookupRoute extends HomeChildRoute {
  static const String routePath = '/servant_member_lookup';

  final ResolvedPersonInfo person;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [person];

  const ServantMemberLookupRoute({required this.person});

  @override
  Widget build(BuildContext context) {
    return ServantMemberLookupScreen(person: person);
  }
}
