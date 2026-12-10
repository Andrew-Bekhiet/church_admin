part of 'package:church_admin/src/core/services/router/app_route.dart';

/// «قانون جديد» or «تعديل القانون» for a class or a service, opened from
/// «قانون <الفصل>»; it closes with the saved rule.
class GroupRuleEditorRoute extends HomeChildRoute {
  static const String routePath = '/group_rule_editor';

  final CoreCohort cohort;

  /// The rule to edit; none for a new rule.
  final GroupRule? rule;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {
    'cohort_kind': cohort.kind.name,
    'is_new': rule == null,
  };

  @override
  List<Object?> get props => [cohort, rule];

  const GroupRuleEditorRoute({required this.cohort, this.rule});

  @override
  Widget build(BuildContext context) {
    return GroupRuleEditorScreen(
      cohort: cohort,
      rule: rule,
      onSaved: (saved) => unawaited(context.router<AppRoute>().pop(saved)),
    );
  }
}
