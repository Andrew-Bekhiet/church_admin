import 'dart:async';
import 'dart:math';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/future_pair_wait.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/notebook_entry_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/servant_requests_reads.dart';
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
  final CoreUserRole Function() _currentRole;
  @override
  final Uuid uuid;
  late final StreamSubscription<CoreForbiddenException> _forbiddenSubscription;
  Future<void>? _inFlightLoad;
  int _generation = 0;
  int _countSeq = 0;
  bool _isCounting = false;

  // The cohorts loaded when a 403 last forced a reload: another 403 on the
  // same cohorts reloads nothing, so a refusal that lasts cannot loop.
  Set<String>? _cohortIdsReloadedOnForbidden;

  /// The classes whose join and edit requests the servant reviews: every cohort
  /// he may view, without the servants cohorts, which have none.
  List<CoreCohort> get requestCohorts => [
    for (final cohort in state.cohorts)
      if (!cohort.isServantsCohort &&
          _currentRole().can(CoreServantPermission.view, cohort))
        cohort,
  ];

  SpiritualNotebookBootstrapCubit({
    required this._notebookApi,
    required this._supervisionApi,
    required Stream<CoreForbiddenException> forbiddenResponses,
    required this._currentRole,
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

  void selectCohort(CoreCohort cohort) {
    final current = state;
    if (current is! SpiritualNotebookBootstrapLoaded) return;
    if (current.selectedCohort?.id == cohort.id) return;

    emit(
      current.copyWith(
        selectedCohort: cohort,
        lastClassId: cohort.isServantsCohort ? current.myClass?.id : cohort.id,
      ),
    );
  }

  /// Selects the cohort a push names by its Core id, loading the cohorts
  /// first, and loading them again when it is not among them.
  Future<void> loadAndSelectCohortByCoreId(String coreCohortId) async {
    await load();
    if (_cohortWithCoreId(coreCohortId) == null) await load(force: true);

    if (_cohortWithCoreId(coreCohortId) case final cohort?) {
      selectCohort(cohort);
    }
  }

  /// Counts the waiting requests again, for a screen that has decided one of
  /// them without listing them all.
  Future<void> recountPendingRequests() =>
      _refreshPendingRequestsCount(_generation);

  /// Takes [decided] requests off the bell's number. While a count is on its
  /// way the number shown may be old, so they are counted again instead.
  void lowerOrRecountPendingRequests(int decided) {
    if (_isCounting) {
      unawaited(recountPendingRequests());

      return;
    }
    setPendingRequestsCount(max(0, state.pendingRequestsCount - decided));
  }

  /// What the bell shows, for a screen that has just listed every waiting
  /// request itself. A count already on its way is then old.
  void setPendingRequestsCount(int count) {
    _countSeq++;
    _isCounting = false;
    final current = state;
    if (current is! SpiritualNotebookBootstrapLoaded) return;
    if (current.pendingRequestsCount == count) return;

    emit(current.copyWith(pendingRequestsCount: count));
  }

  /// The library answered that it is off for him: the drawer stops offering it,
  /// across reloads, until he signs out.
  void hideLibrary() {
    final current = state;
    if (current is! SpiritualNotebookBootstrapLoaded ||
        current.isLibraryReportedOff) {
      return;
    }

    emit(current.copyWith(isLibraryReportedOff: true));
  }

  /// Marks the inbox item a push opened read; a failure is left for the
  /// inbox to show.
  Future<void> markInboxItemOpened({
    required String profileId,
    required String inboxItemId,
  }) => runCoreWrite(
    action: (#markInboxItemOpened, inboxItemId),
    content: null,
    write: (opId) => _notebookApi.markInboxItemRead(
      profileId: profileId,
      itemId: inboxItemId,
      opId: opId,
    ),
    onSuccess: (_) => null,
    onFailure: (_) => null,
  );

  // A 403 `forbidden` may mean an assignment was removed: reload the cohorts
  // the user may follow, once per set of cohorts.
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

  // Never fails: every failure ends in [_showFailure].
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
          selectedCohort: _pickCohort(
            cohorts,
            previousId: latest.selectedCohort?.id,
            lastClassId: latest.lastClassId,
          ),
          lastClassId: latest.lastClassId,
          program: program,
          pendingRequestsCount: latest.pendingRequestsCount,
          isLibraryReportedOff: latest.isLibraryReportedOff,
        ),
      );
      unawaited(_refreshPendingRequestsCount(generation));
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

  // A failed first load shows why; a failed reload keeps what it had.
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

  // The cohort selected before, else the class selected last, else the first
  // class or service, else the servants cohort. A cohort the Core has deleted
  // is never picked.
  CoreCohort? _pickCohort(
    List<CoreCohort> cohorts, {
    required String? previousId,
    required String? lastClassId,
  }) {
    final live = cohorts.whereNot((c) => c.deleted);

    return live.firstWhereOrNull((c) => c.id == previousId) ??
        live.firstWhereOrNull((c) => c.id == lastClassId) ??
        live.firstWhereOrNull((c) => !c.isServantsCohort) ??
        live.firstOrNull;
  }

  // Counts the join and edit requests waiting in all his classes, for the
  // bell. A service lists its classes' requests too, so a class whose service
  // he reviews is read through it alone.
  Future<void> _refreshPendingRequestsCount(int generation) async {
    final countId = ++_countSeq;
    final cohorts = requestCohorts;
    if (cohorts.isEmpty) {
      setPendingRequestsCount(0);

      return;
    }

    final refs = {for (final cohort in cohorts) cohort.ref};
    _isCounting = true;
    try {
      final waiting = await _supervisionApi.getRequestsIn([
        for (final cohort in cohorts)
          if (!refs.contains(cohort.parentRef)) cohort,
      ]);
      if (_isStale(generation) || countId != _countSeq) return;

      setPendingRequestsCount(waiting.count);
    } on CoreApiException {
      if (countId == _countSeq) _isCounting = false;
    }
  }

  CoreCohort? _cohortWithCoreId(String coreCohortId) =>
      state.cohorts.firstWhereOrNull((cohort) => cohort.id == coreCohortId);

  @override
  Future<void> close() {
    unawaited(_forbiddenSubscription.cancel());

    return super.close();
  }
}
