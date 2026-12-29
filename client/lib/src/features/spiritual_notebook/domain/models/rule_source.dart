import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Who a rule, or one item of it, comes from.
@coreEnum
enum RuleSource {
  /// The stage's own rule.
  program('program', 'قانون المرحلة الافتراضي'),

  /// Set by a servant or the priest.
  personal('personal', 'قانون شخصي'),

  /// A rule set for a whole class or service; its label is the one used when
  /// the Core does not name the class or service.
  cohort('cohort', 'من قانون جماعي'),

  /// Added by the servant himself on top of his rule.
  own('own', 'ضافه لنفسه');

  final String wireName;
  final String label;

  const RuleSource(this.wireName, this.label);

  /// [label] as said to the person whose rule it is.
  String get labelToItsWriter => this == own ? 'ضفته لنفسك' : label;
}
