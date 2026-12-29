import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum CoreCohortKind {
  service('service'),
  classCohort('class'),
  group('group'),
  servants('servants');

  final String wireName;

  String get label => t.notebookClass.cohortKind(kind: this);

  /// The button that opens the cohort's own rules; none on a group, which
  /// has no rule of its own.
  String? get rulesLabel => switch (this) {
    service => t.notebookRules.groupRules.rulesOf.service,
    classCohort => t.notebookRules.groupRules.rulesOf.classCohort,
    servants => t.notebookRules.groupRules.rulesOf.servants,
    group => null,
  };

  const CoreCohortKind(this.wireName);

  /// [name] after [label], unless it starts with it.
  String named(String name) => name.startsWith(label) ? name : '$label $name';
}
