import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:equatable/equatable.dart';

sealed class SpiritualNotebookBootstrapState extends Equatable {
  CoreProfile? get profile => null;

  List<CoreCohort> get cohorts => const [];

  CoreCohort? get selectedCohort => null;

  /// The class or service selected last, a servants cohort aside.
  String? get lastClassId => null;

  ProgramCatalog? get program => null;

  int get pendingRequestsCount => 0;

  /// The library answered that it is off for him, though [profile] lists it.
  bool get isLibraryReportedOff => false;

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
  /// The class to go back to from a servants cohort; null until a cohort is
  /// picked by hand.
  final String? lastClassId;
  @override
  final ProgramCatalog? program;
  @override
  final int pendingRequestsCount;
  @override
  final bool isLibraryReportedOff;

  @override
  List<Object?> get props => [
    profile,
    cohorts,
    selectedCohort,
    lastClassId,
    program,
    pendingRequestsCount,
    isLibraryReportedOff,
  ];

  const SpiritualNotebookBootstrapLoaded({
    required this.cohorts,
    this.pendingRequestsCount = 0,
    this.isLibraryReportedOff = false,
    this.profile,
    this.selectedCohort,
    this.lastClassId,
    this.program,
  });

  SpiritualNotebookBootstrapLoaded copyWith({
    List<CoreCohort>? cohorts,
    CoreCohort? selectedCohort,
    String? lastClassId,
    ProgramCatalog? program,
    int? pendingRequestsCount,
    bool? isLibraryReportedOff,
  }) => SpiritualNotebookBootstrapLoaded(
    profile: profile,
    cohorts: cohorts ?? this.cohorts,
    selectedCohort: selectedCohort ?? this.selectedCohort,
    lastClassId: lastClassId ?? this.lastClassId,
    program: program ?? this.program,
    pendingRequestsCount: pendingRequestsCount ?? this.pendingRequestsCount,
    isLibraryReportedOff: isLibraryReportedOff ?? this.isLibraryReportedOff,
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
        lastClassId: loaded.lastClassId,
        program: loaded.program,
        pendingRequestsCount: loaded.pendingRequestsCount,
        isLibraryReportedOff: loaded.isLibraryReportedOff,
      );
}
