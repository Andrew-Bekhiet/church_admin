import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// How a class's or service's rule meets a person's own (`mode`).
@coreEnum
enum GroupRuleMode {
  /// Adds its items to the person's rule.
  add('add'),

  /// Is the person's whole rule.
  replace('replace');

  final String wireName;

  String get label => t.notebookRules.groupRules.mode(mode: this);

  const GroupRuleMode(this.wireName);
}
