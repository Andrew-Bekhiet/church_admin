import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';

extension CoreCohortKindInWords on CoreCohortKind {
  /// The button that opens the cohort's own rules; none on a group, which
  /// has no rule of its own.
  String? rulesLabelIn(Translations texts) => switch (this) {
    CoreCohortKind.service => texts.notebookRules.groupRules.rulesOf.service,
    CoreCohortKind.classCohort =>
      texts.notebookRules.groupRules.rulesOf.classCohort,
    CoreCohortKind.servants => texts.notebookRules.groupRules.rulesOf.servants,
    CoreCohortKind.group => null,
  };

  /// [name] after what this is called, unless it starts with it.
  String namedIn(Translations texts, String name) {
    final kindName = texts.notebookClass.cohortKind(kind: this);

    return name.startsWith(kindName) ? name : '$kindName $name';
  }
}
