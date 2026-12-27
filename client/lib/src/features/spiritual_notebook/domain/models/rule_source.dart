import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Who a rule, or one item of it, comes from.
@coreEnum
enum RuleSource {
  /// The stage's own rule.
  program('program'),

  /// Set by a servant or the priest.
  personal('personal'),

  /// A rule set for a whole class or service; its label is the one used when
  /// the Core does not name the class or service.
  cohort('cohort'),

  /// Added by the servant himself on top of his rule.
  own('own');

  final String wireName;

  String get label => t.notebookRules.source(source: this);

  const RuleSource(this.wireName);

  /// [label] as said to the person whose rule it is.
  String get labelToItsWriter =>
      this == own ? t.notebookRules.sourceToItsWriter.own : label;
}
