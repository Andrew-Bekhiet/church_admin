import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

sealed class SpiritualNotebookBootstrapState extends Equatable {
  CoreProfile? get profile => null;

  List<CoreCohort> get cohorts => const [];

  CoreCohort? get selectedCohort => null;

  ProgramCatalog? get program => null;

  int get pendingRequestsCount => 0;

  bool get isLoading => false;

  /// Why the first load failed.
  CoreApiException? get error => null;

  @override
  List<Object?> get props => const [];

  const SpiritualNotebookBootstrapState();
}

final class SpiritualNotebookBootstrapInitial
    extends SpiritualNotebookBootstrapState {
  const SpiritualNotebookBootstrapInitial();
}

final class SpiritualNotebookBootstrapLoading
    extends SpiritualNotebookBootstrapState {
  @override
  bool get isLoading => true;

  const SpiritualNotebookBootstrapLoading();
}

final class SpiritualNotebookBootstrapFailed
    extends SpiritualNotebookBootstrapState {
  @override
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const SpiritualNotebookBootstrapFailed({required this.error});
}

final class SpiritualNotebookBootstrapLoaded
    extends SpiritualNotebookBootstrapState {
  @override
  final CoreProfile? profile;
  @override
  final List<CoreCohort> cohorts;
  @override
  final CoreCohort? selectedCohort;
  @override
  final ProgramCatalog? program;
  @override
  final int pendingRequestsCount;

  @override
  List<Object?> get props => [
    profile,
    cohorts,
    selectedCohort,
    program,
    pendingRequestsCount,
  ];

  const SpiritualNotebookBootstrapLoaded({
    required this.cohorts,
    this.pendingRequestsCount = 0,
    this.profile,
    this.selectedCohort,
    this.program,
  });

  SpiritualNotebookBootstrapLoaded copyWith({
    List<CoreCohort>? cohorts,
    CoreCohort? selectedCohort,
    ProgramCatalog? program,
    int? pendingRequestsCount,
  }) => SpiritualNotebookBootstrapLoaded(
    profile: profile,
    cohorts: cohorts ?? this.cohorts,
    selectedCohort: selectedCohort ?? this.selectedCohort,
    program: program ?? this.program,
    pendingRequestsCount: pendingRequestsCount ?? this.pendingRequestsCount,
  );
}

final class SpiritualNotebookBootstrapReloading
    extends SpiritualNotebookBootstrapLoaded {
  @override
  bool get isLoading => true;

  SpiritualNotebookBootstrapReloading.of(
    SpiritualNotebookBootstrapLoaded loaded,
  ) : super(
        profile: loaded.profile,
        cohorts: loaded.cohorts,
        selectedCohort: loaded.selectedCohort,
        program: loaded.program,
        pendingRequestsCount: loaded.pendingRequestsCount,
      );
}
