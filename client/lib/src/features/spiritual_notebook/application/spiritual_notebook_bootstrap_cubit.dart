import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class SpiritualNotebookBootstrapCubit
    extends Cubit<SpiritualNotebookBootstrapState> {
  static SpiritualNotebookBootstrapCubit get I =>
      globalProviderContainer.read(spiritualNotebookBootstrapCubitProvider);

  final CoreNotebookApi _notebookApi;
  final CoreSupervisionApi _supervisionApi;
  final Uuid _uuid;
  late final StreamSubscription<CoreForbiddenException> _forbiddenSubscription;
  Future<void>? _inFlightLoad;
  int _generation = 0;

  SpiritualNotebookBootstrapCubit({
    required this._notebookApi,
    required this._supervisionApi,
    required Stream<CoreForbiddenException> forbiddenResponses,
    this._uuid = const Uuid(),
  }) : super(const SpiritualNotebookBootstrapInitial()) {
    _forbiddenSubscription = forbiddenResponses.listen(
      (_) => unawaited(load(force: true)),
    );
  }

  Future<void> load({bool force = false}) {
    if (_inFlightLoad case final pending?) return pending;
    if (!force && state is SpiritualNotebookBootstrapLoaded) {
      return Future.value();
    }

    final loading = _load();
    _inFlightLoad = loading;
    unawaited(
      loading.whenComplete(() {
        if (identical(_inFlightLoad, loading)) _inFlightLoad = null;
      }),
    );

    return loading;
  }

  void reset() {
    _generation++;
    _inFlightLoad = null;
    if (isClosed) return;
    emit(const SpiritualNotebookBootstrapInitial());
  }

  void selectCohort(CoreCohort cohort) {
    final current = state;
    if (current is! SpiritualNotebookBootstrapLoaded) return;
    if (current.selectedCohort?.id == cohort.id) return;

    emit(current.copyWith(selectedCohort: cohort, pendingRequestsCount: 0));
    unawaited(_refreshPendingRequestsCount(_generation));
  }

  Future<void> selectCohortByCoreId(String coreCohortId) async {
    await load();
    if (_cohortWithCoreId(coreCohortId) == null) await load(force: true);

    if (_cohortWithCoreId(coreCohortId) case final cohort?) {
      selectCohort(cohort);
    }
  }

  /// Counts the selected class's waiting requests again, for a push about a
  /// new one.
  Future<void> refreshPendingRequestsCount() =>
      _refreshPendingRequestsCount(_generation);

  void setPendingRequestsCount(int count) {
    final current = state;
    if (current is! SpiritualNotebookBootstrapLoaded) return;
    if (current.pendingRequestsCount == count) return;

    emit(current.copyWith(pendingRequestsCount: count));
  }

  void hideTabOfDisabledFeature(HomeTab tab) {
    final current = state;
    if (current is! SpiritualNotebookBootstrapLoaded) return;
    if (current.tabsReportedDisabled.contains(tab)) return;

    emit(
      current.copyWith(
        tabsReportedDisabled: {...current.tabsReportedDisabled, tab},
      ),
    );
  }

  Future<void> markInboxItemOpened({
    required String profileId,
    required String inboxItemId,
  }) async {
    try {
      await _notebookApi.markInboxItemRead(
        profileId: profileId,
        itemId: inboxItemId,
        opId: _uuid.v4(),
      );
    } on CoreApiException {
      return;
    }
  }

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
          pendingRequestsCount: latest.pendingRequestsCount,
          tabsReportedDisabled: latest is SpiritualNotebookBootstrapLoaded
              ? latest.tabsReportedDisabled
              : const {},
        ),
      );
      unawaited(_refreshPendingRequestsCount(generation));
    } on CoreApiException catch (exception) {
      if (_isStale(generation)) return;

      emit(
        previous is SpiritualNotebookBootstrapLoaded
            ? previous
            : SpiritualNotebookBootstrapFailed(
                errorMessage: exception.userMessage,
              ),
      );
    }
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

  CoreCohort? _pickCohort(List<CoreCohort> cohorts, String? previousId) =>
      cohorts.firstWhereOrNull((c) => c.id == previousId) ??
      cohorts.firstWhereOrNull((c) => !c.isServantsCohort) ??
      cohorts.firstOrNull;

  /// Counts the selected class's link requests, «طلبات مستنياك»
  /// (church-admin.md §A16).
  Future<void> _refreshPendingRequestsCount(int generation) async {
    final cohort = state.selectedCohort;
    if (cohort == null || cohort.isServantsCohort) return;

    try {
      final linkRequests = await _supervisionApi.getLinkRequests(cohort.id);
      if (_isStale(generation) || state.selectedCohort?.id != cohort.id) {
        return;
      }

      setPendingRequestsCount(linkRequests.length);
    } on CoreApiException {
      return;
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
