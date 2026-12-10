import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:rxdart/rxdart.dart';

extension RequestCohortsWhileShown on SpiritualNotebookBootstrapCubit {
  /// The classes whose requests a screen lists while it listens: once the
  /// cohorts are loaded, then whenever they change, never twice in a row for
  /// the same classes, as each read of edit requests is logged for every
  /// requester.
  Stream<List<CoreCohort>> get requestCohortsWhileShown => stream
      .startWith(state)
      .whereType<SpiritualNotebookBootstrapLoaded>()
      .map((_) => requestCohorts)
      .distinct(const ListEquality<CoreCohort>().equals);
}
