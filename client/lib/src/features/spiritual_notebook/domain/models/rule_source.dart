import 'package:church_admin/church_admin.dart';

/// Who a rule comes from.
@coreEnum
enum RuleSource {
  /// The stage's own rule.
  program('program', 'قانون المرحلة الافتراضي'),

  /// Set by a servant or the priest.
  personal('personal', 'قانون شخصي');

  final String wireName;
  final String label;

  const RuleSource(this.wireName, this.label);
}
