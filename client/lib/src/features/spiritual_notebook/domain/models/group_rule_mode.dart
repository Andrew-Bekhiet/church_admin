import 'package:collection/collection.dart';

/// How a class's or service's rule meets a person's own (`mode`).
enum GroupRuleMode {
  /// Adds its items to the person's rule.
  add(
    'add',
    'بنود زيادة',
    choiceLabel: 'زوّد بنود',
    effectInWords: 'بيتضاف على قانون كل واحد',
  ),

  /// Is the person's whole rule.
  replace(
    'replace',
    'قانون كامل',
    choiceLabel: 'قانون كامل',
    effectInWords: 'بياخد مكان قانون كل واحد',
  );

  static GroupRuleMode fromWire(String? raw) =>
      values.firstWhereOrNull((v) => v.wireName == raw) ?? add;

  final String wireName;
  final String label;

  /// Its name where the editor asks «النوع».
  final String choiceLabel;

  /// What it does to each person's own rule.
  final String effectInWords;

  const GroupRuleMode(
    this.wireName,
    this.label, {
    required this.choiceLabel,
    required this.effectInWords,
  });
}
