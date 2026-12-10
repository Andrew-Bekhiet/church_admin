import 'package:collection/collection.dart';

/// How a class's or service's rule meets a person's own (`mode`).
enum GroupRuleMode {
  /// Adds its items to the person's rule.
  add('add', 'بنود زيادة'),

  /// Is the person's whole rule.
  replace('replace', 'قانون كامل');

  static GroupRuleMode fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? add;

  final String wireName;
  final String label;

  const GroupRuleMode(this.wireName, this.label);
}
