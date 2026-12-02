import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SpiritualNotebookBootstrapCubit
    extends Cubit<SpiritualNotebookBootstrapState> {
  static SpiritualNotebookBootstrapCubit get I =>
      globalProviderContainer.read(spiritualNotebookBootstrapCubitProvider);

  final CoreNotebookApi _notebookApi;
  final CoreSupervisionApi _supervisionApi;

  SpiritualNotebookBootstrapCubit({
    required this._notebookApi,
    required this._supervisionApi,
  }) : super(const SpiritualNotebookBootstrapState());

  Future<void> load({bool force = false}) async {
    if (state.isLoading) return;
    if (!force && state.hasLoaded) return;

    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final results = await Future.wait([
        _notebookApi.getProfiles(),
        _supervisionApi.getCohorts(),
      ]);
      if (isClosed) return;

      final profiles = results.first as List<CoreProfile>;
      final cohorts = results[1] as List<CoreCohort>;
      final profile = profiles.firstOrNull;
      final selectedCohort = _pickCohort(cohorts, state.selectedCohort?.id);

      ProgramCatalog? program = state.program;
      final programId = profile?.programId;
      if (programId != null && programId.isNotEmpty) {
        try {
          program = await _notebookApi.getProgram(programId);
        } on CoreApiException {
          program = state.program;
        }
      }
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          profile: () => profile,
          cohorts: cohorts,
          selectedCohort: () => selectedCohort,
          program: () => program,
        ),
      );
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => exception.userMessage,
        ),
      );
    }
  }

  Future<void> reset() async {
    if (isClosed) return;
    emit(const SpiritualNotebookBootstrapState());
  }

  void selectCohort(CoreCohort cohort) {
    if (state.selectedCohort?.id == cohort.id) return;
    emit(state.copyWith(selectedCohort: () => cohort));
  }

  void setPendingRequestsCount(int count) {
    if (state.pendingRequestsCount == count) return;
    emit(state.copyWith(pendingRequestsCount: count));
  }

  CoreCohort? _pickCohort(List<CoreCohort> cohorts, String? previousId) {
    if (cohorts.isEmpty) return null;
    if (previousId != null) {
      final match = cohorts.firstWhereOrNull((c) => c.id == previousId);
      if (match != null) return match;
    }

    return cohorts.firstWhereOrNull((c) => !c.isServantsCohort) ??
        cohorts.first;
  }
}
