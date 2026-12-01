import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class SpiritualNotebookBootstrapState extends Equatable {
  final bool isLoading;
  final CoreProfile? profile;
  final List<CoreCohort> cohorts;
  final CoreCohort? selectedCohort;
  final ProgramCatalog? program;
  final int pendingRequestsCount;
  final String? errorMessage;

  bool get hasLoaded => profile != null || cohorts.isNotEmpty;

  @override
  List<Object?> get props => [
    isLoading,
    profile,
    cohorts,
    selectedCohort,
    program,
    pendingRequestsCount,
    errorMessage,
  ];

  const SpiritualNotebookBootstrapState({
    this.isLoading = false,
    this.cohorts = const [],
    this.pendingRequestsCount = 0,
    this.profile,
    this.selectedCohort,
    this.program,
    this.errorMessage,
  });

  SpiritualNotebookBootstrapState copyWith({
    bool? isLoading,
    CoreProfile? Function()? profile,
    List<CoreCohort>? cohorts,
    CoreCohort? Function()? selectedCohort,
    ProgramCatalog? Function()? program,
    int? pendingRequestsCount,
    String? Function()? errorMessage,
  }) => SpiritualNotebookBootstrapState(
    isLoading: isLoading ?? this.isLoading,
    profile: profile != null ? profile() : this.profile,
    cohorts: cohorts ?? this.cohorts,
    selectedCohort: selectedCohort != null
        ? selectedCohort()
        : this.selectedCohort,
    program: program != null ? program() : this.program,
    pendingRequestsCount: pendingRequestsCount ?? this.pendingRequestsCount,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
