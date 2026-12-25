part of 'package:church_admin/src/core/services/router/app_route.dart';

/// «قانون جديد» or «تعديل القانون» for a class or a service, opened from
/// «قانون <الفصل>»; it closes with the saved rule.
class GroupRuleEditorRoute extends HomeChildRoute {
  static const String routePath = '/group_rule_editor';

  final CoreCohort cohort;

  /// The rule to edit; none for a new rule.
  final GroupRule? rule;

  /// The program items a rule on the cohort may hold.
  final List<RuleItem> offered;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {
    'cohort_kind': cohort.kind.name,
    'is_new': rule == null,
  };

  @override
  List<Object?> get props => [cohort, rule, offered];

  const GroupRuleEditorRoute({
    required this.cohort,
    required this.offered,
    this.rule,
  });

  @override
  Widget build(BuildContext context) {
    return GroupRuleEditorScreen(
      cohort: cohort,
      rule: rule,
      offered: offered,
      onSaved: (saved) {
        final router = context.router<AppRoute>();
        // He may have left already: a pop now would close the list under it.
        if (router.stack.last == this) unawaited(router.pop(saved));
      },
    );
  }
}
