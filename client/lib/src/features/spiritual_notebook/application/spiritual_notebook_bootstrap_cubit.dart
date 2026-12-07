import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class SpiritualNotebookBootstrapCubit
    extends Cubit<SpiritualNotebookBootstrapState>
    with CoreWriteRunner<SpiritualNotebookBootstrapState> {
  static SpiritualNotebookBootstrapCubit get I =>
      globalProviderContainer.read(spiritualNotebookBootstrapCubitProvider);

  final CoreNotebookApi _notebookApi;
  final CoreSupervisionApi _supervisionApi;
  @override
  final Uuid uuid;
  late final StreamSubscription<CoreForbiddenException> _forbiddenSubscription;
  Future<void>? _inFlightLoad;
  int _generation = 0;

  /// The cohorts loaded when a 403 last forced a reload: another 403 on the
  /// same cohorts reloads nothing, so a refusal that lasts cannot loop.
  Set<String>? _cohortIdsReloadedOnForbidden;

  SpiritualNotebookBootstrapCubit({
    required this._notebookApi,
    required this._supervisionApi,
    required Stream<CoreForbiddenException> forbiddenResponses,
    this.uuid = const Uuid(),
  }) : super(const SpiritualNotebookBootstrapInitial()) {
    _forbiddenSubscription = forbiddenResponses.listen(
      (_) => _reloadOnForbidden(),
    );
  }

  Future<void> load({bool force = false}) {
    if (_inFlightLoad case final pending?) return pending;
    if (!force && state is SpiritualNotebookBootstrapLoaded) {
      return Future.value();
    }

    final loading = _load();
    _inFlightLoad = loading;

    return loading;
  }

  void reset() {
    _generation++;
    _inFlightLoad = null;
    _cohortIdsReloadedOnForbidden = null;
    if (isClosed) return;
    emit(const SpiritualNotebookBootstrapInitial());
  }

  /// Marks the inbox item a push opened read; a failure is left for the
  /// inbox to show.
  Future<void> markInboxItemOpened({
    required String profileId,
    required String inboxItemId,
  }) => runCoreWrite(
    action: (#markInboxItemOpened, inboxItemId),
    write: (opId) => _notebookApi.markInboxItemRead(
      profileId: profileId,
      itemId: inboxItemId,
      opId: opId,
    ),
    onSuccess: (_) => null,
    onFailure: (_) => null,
  );

  /// A 403 `forbidden` may mean an assignment was removed: reload the cohorts
  /// the user may follow, once per set of cohorts.
  void _reloadOnForbidden() {
    if (_inFlightLoad != null) return;

    final cohortIds = {for (final cohort in state.cohorts) cohort.id};
    if (const SetEquality<String>().equals(
      cohortIds,
      _cohortIdsReloadedOnForbidden,
    )) {
      return;
    }

    _cohortIdsReloadedOnForbidden = cohortIds;
    unawaited(load(force: true));
  }

  /// Never fails: every failure ends in [_showFailure].
  Future<void> _load() async {
    final generation = _generation;
    final previous = state;
    emit(
      previous is SpiritualNotebookBootstrapLoaded
          ? SpiritualNotebookBootstrapReloading.of(previous)
          : const SpiritualNotebookBootstrapLoading(),
    );

    try {
      final (profiles, cohorts) = await (
        _notebookApi.getProfiles(),
        _supervisionApi.getCohorts(),
      ).waitRethrowingFirstError();
      if (_isStale(generation)) return;

      final profile = profiles.firstOrNull;
      final program = await _programOf(profile) ?? previous.program;
      if (_isStale(generation)) return;

      final latest = state;
      emit(
        SpiritualNotebookBootstrapLoaded(
          profile: profile,
          cohorts: cohorts,
          selectedCohort: _pickCohort(cohorts, latest.selectedCohort?.id),
          program: program,
        ),
      );
    } on CoreApiException catch (exception) {
      _showFailure(exception, previous: previous, generation: generation);
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      _showFailure(
        CoreServerException.unexpected(error),
        previous: previous,
        generation: generation,
      );
    } finally {
      if (!_isStale(generation)) _inFlightLoad = null;
    }
  }

  /// A failed first load shows why; a failed reload keeps what it had.
  void _showFailure(
    CoreApiException error, {
    required SpiritualNotebookBootstrapState previous,
    required int generation,
  }) {
    if (_isStale(generation)) return;

    emit(
      previous is SpiritualNotebookBootstrapLoaded
          ? previous
          : SpiritualNotebookBootstrapFailed(error: error),
    );
  }

  bool _isStale(int generation) => isClosed || generation != _generation;

  Future<ProgramCatalog?> _programOf(CoreProfile? profile) async {
    final programId = profile?.programId;
    if (programId == null || programId.isEmpty) return null;

    try {
      return await _notebookApi.getProgram(programId);
    } on CoreApiException {
      return null;
    }
  }

  /// The cohort selected before, else the first class or service, else the
  /// servants cohort. A cohort the Core has deleted is never picked.
  CoreCohort? _pickCohort(List<CoreCohort> cohorts, String? previousId) {
    final live = cohorts.whereNot((c) => c.deleted);

    return live.firstWhereOrNull((c) => c.id == previousId) ??
        live.firstWhereOrNull((c) => !c.isServantsCohort) ??
        live.firstOrNull;
  }

  @override
  Future<void> close() {
    unawaited(_forbiddenSubscription.cancel());

    return super.close();
  }
}
