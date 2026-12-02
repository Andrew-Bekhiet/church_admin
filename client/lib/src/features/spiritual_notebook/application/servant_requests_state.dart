import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantRequestsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<LinkRequest> linkRequests;
  final List<EditRequest> editRequests;
  final String? toastMessage;
  final String? errorMessage;

  int get totalCount => linkRequests.length + editRequests.length;

  bool get hasProvisionalHighLinks =>
      linkRequests.any((r) => r.isProvisional && r.tier == 'high');

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    linkRequests,
    editRequests,
    toastMessage,
    errorMessage,
  ];

  const ServantRequestsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.linkRequests = const [],
    this.editRequests = const [],
    this.toastMessage,
    this.errorMessage,
  });

  ServantRequestsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<LinkRequest>? linkRequests,
    List<EditRequest>? editRequests,
    String? Function()? toastMessage,
    String? Function()? errorMessage,
  }) => ServantRequestsState(
    isLoading: isLoading ?? this.isLoading,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    linkRequests: linkRequests ?? this.linkRequests,
    editRequests: editRequests ?? this.editRequests,
    toastMessage: toastMessage != null ? toastMessage() : this.toastMessage,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
