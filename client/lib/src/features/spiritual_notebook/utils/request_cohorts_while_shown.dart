import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:collection/collection.dart';
import 'package:rxdart/rxdart.dart';

extension RequestCohortsWhileShown on SpiritualNotebookBootstrapCubit {
  CoreCohort? reviewableCohortWithId(String? id) =>
      requestCohorts.firstWhereOrNull((cohort) => cohort.id == id);

  /// The classes whose requests a screen lists while it listens: once the
  /// cohorts are loaded, then whenever they change, never twice in a row for
  /// the same classes, as each read of edit requests is logged for every
  /// requester.
  Stream<List<CoreCohort>> get requestCohortsWhileShown => stream
      .startWith(state)
      .whereType<SpiritualNotebookBootstrapLoaded>()
      .map((_) => requestCohorts)
      .distinct(const ListEquality<CoreCohort>().equals);

  /// [requestCohortsWhileShown] narrowed to the selected cohort; empty when
  /// he may not review its requests.
  Stream<List<CoreCohort>> get selectedRequestCohortWhileShown => stream
      .startWith(state)
      .whereType<SpiritualNotebookBootstrapLoaded>()
      .map(
        (bootstrap) => [
          ?reviewableCohortWithId(bootstrap.selectedCohort?.id),
        ],
      )
      .distinct(const ListEquality<CoreCohort>().equals);
}
