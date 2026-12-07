import 'package:church_admin/church_admin.dart';
import 'package:rxdart/rxdart.dart';

extension SelectedCohortWhileShown on SpiritualNotebookBootstrapCubit {
  /// The selected cohort while [home] shows [tab]: when the tab first shows
  /// and when another cohort is picked, never twice in a row for the same
  /// cohort, as each read is logged for every member (church-admin.md §A14).
  Stream<CoreCohort> selectedCohortWhileShown(HomeCubit home, HomeTab tab) =>
      Rx.combineLatest2(
        stream.startWith(state).map((bootstrap) => bootstrap.selectedCohort),
        home.stream
            .startWith(home.state)
            .map((homeState) => homeState.currentTab == tab),
        (cohort, isShown) => isShown ? cohort : null,
      ).whereType<CoreCohort>().distinct(
        (previous, next) => previous.id == next.id,
      );
}
