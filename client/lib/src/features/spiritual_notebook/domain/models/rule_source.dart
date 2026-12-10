import 'package:collection/collection.dart';

/// Who a rule, or one item of it, comes from.
enum RuleSource {
  /// The stage's own rule.
  program('program', 'قانون المرحلة الافتراضي'),

  /// Set by a servant or the priest.
  personal('personal', 'قانون شخصي'),

  /// A rule set for a whole class or service; its label is the one used when
  /// the Core does not name the class or service.
  cohort('cohort', 'من قانون جماعي');

  static RuleSource fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? program;

  final String wireName;
  final String label;

  const RuleSource(this.wireName, this.label);
}
