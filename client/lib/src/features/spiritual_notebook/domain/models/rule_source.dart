import 'package:collection/collection.dart';

/// Who a rule comes from.
enum RuleSource {
  /// The stage's own rule.
  program('program', 'قانون المرحلة الافتراضي'),

  /// Set by a servant or the priest.
  personal('personal', 'قانون شخصي');

  static RuleSource fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? program;

  final String wireName;
  final String label;

  const RuleSource(this.wireName, this.label);
}
