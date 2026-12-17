import 'package:church_admin/church_admin.dart';
import 'package:rxdart/rxdart.dart';

extension MyClassWhileShown on SpiritualNotebookBootstrapCubit {
  /// The class «فصلي» shows while the home listens: at once and when it
  /// changes, never twice in a row for the same class, as each read of its
  /// summary is logged for every member.
  Stream<CoreCohort> get myClassWhileShown => stream
      .startWith(state)
      .map((bootstrap) => bootstrap.myClass)
      .whereType<CoreCohort>()
      .distinct((previous, next) => previous.id == next.id);
}
