import 'package:church_admin/church_admin.dart';
import 'package:rxdart/rxdart.dart';

extension SelectedCohortWhileShown on SpiritualNotebookBootstrapCubit {
  /// The selected cohort while a screen listens: at once and when another
  /// cohort is picked, never twice in a row for the same cohort, as each read
  /// is logged for every member.
  Stream<CoreCohort> get selectedCohortWhileShown => stream
      .startWith(state)
      .map((bootstrap) => bootstrap.selectedCohort)
      .whereType<CoreCohort>()
      .distinct((previous, next) => previous.id == next.id);
}
