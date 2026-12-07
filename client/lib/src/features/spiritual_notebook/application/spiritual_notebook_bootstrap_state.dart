import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

sealed class SpiritualNotebookBootstrapState extends Equatable {
  static const String _notebookFeature = 'notebook';

  CoreProfile? get profile => null;

  List<CoreCohort> get cohorts => const [];

  CoreCohort? get selectedCohort => null;

  ProgramCatalog? get program => null;

  int get pendingRequestsCount => 0;

  bool get isLoading => false;

  /// Why the first load failed.
  CoreApiException? get error => null;

  Set<HomeTab> get disabledTabs => const {};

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
  final Set<HomeTab> tabsReportedDisabled;

  @override
  Set<HomeTab> get disabledTabs => {
    ...tabsReportedDisabled,
    if (profile case final profile?
        when !profile.hasFeature(
          SpiritualNotebookBootstrapState._notebookFeature,
        ))
      HomeTab.servantNotebook,
  };

  @override
  List<Object?> get props => [
    profile,
    cohorts,
    selectedCohort,
    program,
    pendingRequestsCount,
    tabsReportedDisabled,
  ];

  const SpiritualNotebookBootstrapLoaded({
    required this.cohorts,
    this.pendingRequestsCount = 0,
    this.tabsReportedDisabled = const {},
    this.profile,
    this.selectedCohort,
    this.program,
  });

  SpiritualNotebookBootstrapLoaded copyWith({
    List<CoreCohort>? cohorts,
    CoreCohort? selectedCohort,
    ProgramCatalog? program,
    int? pendingRequestsCount,
    Set<HomeTab>? tabsReportedDisabled,
  }) => SpiritualNotebookBootstrapLoaded(
    profile: profile,
    cohorts: cohorts ?? this.cohorts,
    selectedCohort: selectedCohort ?? this.selectedCohort,
    program: program ?? this.program,
    pendingRequestsCount: pendingRequestsCount ?? this.pendingRequestsCount,
    tabsReportedDisabled: tabsReportedDisabled ?? this.tabsReportedDisabled,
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
        tabsReportedDisabled: loaded.tabsReportedDisabled,
      );
}
