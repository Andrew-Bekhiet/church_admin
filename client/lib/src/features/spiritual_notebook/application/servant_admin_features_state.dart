import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantAdminFeaturesState extends Equatable {
  final bool isLoading;
  final bool isSaving;
  final bool isForbidden;
  final String selectedScope;
  final AdminFeatureTable? table;
  final int? minIndependentStudyYear;
  final String? errorMessage;
  final String? toastMessage;

  List<AdminFeatureRow> get filteredRows {
    final rows = table?.rows ?? const <AdminFeatureRow>[];
    if (selectedScope == 'all') return rows;

    return rows.where((row) => row.scope == selectedScope).toList();
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSaving,
    isForbidden,
    selectedScope,
    table,
    minIndependentStudyYear,
    errorMessage,
    toastMessage,
  ];

  const ServantAdminFeaturesState({
    this.isLoading = false,
    this.isSaving = false,
    this.isForbidden = false,
    this.selectedScope = 'all',
    this.table,
    this.minIndependentStudyYear,
    this.errorMessage,
    this.toastMessage,
  });

  ServantAdminFeaturesState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isForbidden,
    String? selectedScope,
    AdminFeatureTable? Function()? table,
    int? Function()? minIndependentStudyYear,
    String? Function()? errorMessage,
    String? Function()? toastMessage,
  }) => ServantAdminFeaturesState(
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    isForbidden: isForbidden ?? this.isForbidden,
    selectedScope: selectedScope ?? this.selectedScope,
    table: table != null ? table() : this.table,
    minIndependentStudyYear: minIndependentStudyYear != null
        ? minIndependentStudyYear()
        : this.minIndependentStudyYear,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    toastMessage: toastMessage != null ? toastMessage() : this.toastMessage,
  );
}
