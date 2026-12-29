import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// A feature the Core can switch off for a church, a stage or a service; a
/// profile's `features` lists the ones on for it, and the Core refuses a call
/// to one that is off.
@coreEnum
enum CoreFeature {
  notebook('notebook'),
  library('library'),
  ruleQuestions('rule_questions'),
  ownRule('own_rule'),
  ruleVerses('rule_verses');

  final String wireName;

  const CoreFeature(this.wireName);
}
