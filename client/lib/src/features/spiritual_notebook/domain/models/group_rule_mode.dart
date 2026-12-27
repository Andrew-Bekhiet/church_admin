import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// How a class's or service's rule meets a person's own (`mode`).
@coreEnum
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
