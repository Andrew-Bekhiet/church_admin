part of 'package:church_admin/src/core/services/router/app_route.dart';

class GroupRuleRoute extends HomeChildRoute {
  static const String routePath = '/group_rule';

  final GroupRule rule;

  final String? inheritedFrom;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [rule, inheritedFrom];

  const GroupRuleRoute({required this.rule, this.inheritedFrom});

  @override
  Widget build(BuildContext context) {
    return GroupRuleScreen(rule: rule, inheritedFrom: inheritedFrom);
  }
}
