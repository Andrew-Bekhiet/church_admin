import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantChildState extends Equatable {
  final bool isLoading;
  final bool isSendingEncouragement;
  final bool encouragementSent;
  final bool personNotSynced;
  final bool featureDisabled;
  final PersonSummary? summary;
  final List<DayRangeItem> last7Days;
  final MedalCollection? medals;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    isLoading,
    isSendingEncouragement,
    encouragementSent,
    personNotSynced,
    featureDisabled,
    summary,
    last7Days,
    medals,
    errorMessage,
  ];

  const ServantChildState({
    this.isLoading = false,
    this.isSendingEncouragement = false,
    this.encouragementSent = false,
    this.personNotSynced = false,
    this.featureDisabled = false,
    this.last7Days = const [],
    this.summary,
    this.medals,
    this.errorMessage,
  });

  ServantChildState copyWith({
    bool? isLoading,
    bool? isSendingEncouragement,
    bool? encouragementSent,
    bool? personNotSynced,
    bool? featureDisabled,
    PersonSummary? Function()? summary,
    List<DayRangeItem>? last7Days,
    MedalCollection? Function()? medals,
    String? Function()? errorMessage,
  }) => ServantChildState(
    isLoading: isLoading ?? this.isLoading,
    isSendingEncouragement:
        isSendingEncouragement ?? this.isSendingEncouragement,
    encouragementSent: encouragementSent ?? this.encouragementSent,
    personNotSynced: personNotSynced ?? this.personNotSynced,
    featureDisabled: featureDisabled ?? this.featureDisabled,
    summary: summary != null ? summary() : this.summary,
    last7Days: last7Days ?? this.last7Days,
    medals: medals != null ? medals() : this.medals,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
