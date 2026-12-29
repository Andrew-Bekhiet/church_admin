import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';

extension RuleSourceInWords on RuleSource {
  /// Its name as said to the person whose rule it is.
  String labelToItsWriterIn(Translations texts) => this == RuleSource.own
      ? texts.notebookRules.sourceToItsWriter.own
      : texts.notebookRules.source(source: this);
}
