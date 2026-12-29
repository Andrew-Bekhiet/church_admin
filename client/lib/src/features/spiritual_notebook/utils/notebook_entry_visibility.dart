import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:collection/collection.dart';

extension NotebookEntryVisibility on SpiritualNotebookBootstrapState {
  /// Whether a way into «نوتتي» shows: only once the servant's profile has
  /// loaded with the notebook feature, so one whose notebook is off never
  /// lands on a page that cannot open.
  bool get offersNotebook => switch (this) {
    SpiritualNotebookBootstrapLoaded(:final profile) =>
      profile?.hasFeature(CoreFeature.notebook) ?? false,
    _ => false,
  };

  /// The selected class, else the one selected last, else the first class or
  /// service the servant has; null when he has none, or only follows servants.
  CoreCohort? get myClass => [
    ?selectedCohort,
    ?cohorts.firstWhereOrNull((cohort) => cohort.id == lastClassId),
    ...cohorts,
  ].firstWhereOrNull((cohort) => !cohort.isServantsCohort && !cohort.deleted);
}
