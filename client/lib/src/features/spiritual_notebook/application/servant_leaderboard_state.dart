import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantLeaderboardState extends Equatable {
  final bool isLoading;
  final bool featureDisabled;
  final String period;
  final int? selectedStudyYear;
  final LeaderboardData? data;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    isLoading,
    featureDisabled,
    period,
    selectedStudyYear,
    data,
    errorMessage,
  ];

  const ServantLeaderboardState({
    this.isLoading = false,
    this.featureDisabled = false,
    this.period = 'year',
    this.selectedStudyYear,
    this.data,
    this.errorMessage,
  });

  ServantLeaderboardState copyWith({
    bool? isLoading,
    bool? featureDisabled,
    String? period,
    int? Function()? selectedStudyYear,
    LeaderboardData? Function()? data,
    String? Function()? errorMessage,
  }) => ServantLeaderboardState(
    isLoading: isLoading ?? this.isLoading,
    featureDisabled: featureDisabled ?? this.featureDisabled,
    period: period ?? this.period,
    selectedStudyYear: selectedStudyYear != null
        ? selectedStudyYear()
        : this.selectedStudyYear,
    data: data != null ? data() : this.data,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
