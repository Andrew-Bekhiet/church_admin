import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';

extension CoreCohortKindRulesLabel on CoreCohortKind {
  /// The button that opens the cohort's own rules; none on a group, which
  /// has no rule of its own.
  String? rulesLabelIn(Translations texts) {
    final labels = texts.notebookRules.groupRules.rulesOf;

    return switch (this) {
      CoreCohortKind.service => labels.service,
      CoreCohortKind.classCohort => labels.classCohort,
      CoreCohortKind.servants => labels.servants,
      CoreCohortKind.group => null,
    };
  }
}
