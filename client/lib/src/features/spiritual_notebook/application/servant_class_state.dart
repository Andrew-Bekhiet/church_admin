import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantClassState extends Equatable {
  final bool isLoading;
  final CohortSummary? summary;
  final Map<String, ResolvedPersonInfo> directory;
  final ServantClassFilter filter;
  final String? errorMessage;

  List<CohortMemberSummary> get filteredMembers {
    final members = summary?.items ?? const <CohortMemberSummary>[];

    return switch (filter) {
      ServantClassFilter.all => members,
      ServantClassFilter.needsFollowUp =>
        members.where((m) => m.needsEncouragement).toList(),
      ServantClassFilter.thirsty =>
        members
            .where((m) => m.linked && m.treeThirstState.needsAttention)
            .toList(),
      ServantClassFilter.notLinked => members.where((m) => !m.linked).toList(),
    };
  }

  @override
  List<Object?> get props => [
    isLoading,
    summary,
    directory,
    filter,
    errorMessage,
  ];

  const ServantClassState({
    this.isLoading = false,
    this.directory = const {},
    this.filter = ServantClassFilter.all,
    this.summary,
    this.errorMessage,
  });

  ServantClassState copyWith({
    bool? isLoading,
    CohortSummary? Function()? summary,
    Map<String, ResolvedPersonInfo>? directory,
    ServantClassFilter? filter,
    String? Function()? errorMessage,
  }) => ServantClassState(
    isLoading: isLoading ?? this.isLoading,
    summary: summary != null ? summary() : this.summary,
    directory: directory ?? this.directory,
    filter: filter ?? this.filter,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
