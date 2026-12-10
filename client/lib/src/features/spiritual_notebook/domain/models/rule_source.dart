import 'package:church_admin/church_admin.dart';

/// Who a rule, or one item of it, comes from.
@coreEnum
enum RuleSource {
  /// The stage's own rule.
  program('program', 'قانون المرحلة الافتراضي'),

  /// Set by a servant or the priest.
  personal('personal', 'قانون شخصي'),

  /// A rule set for a whole class or service.
  cohort('cohort', 'من قانون الفصل');

  final String wireName;
  final String label;

  const RuleSource(this.wireName, this.label);
}
