import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantNotebookState extends Equatable {
  final bool isLoading;
  final String selectedDay;
  final DayView? dayView;
  final List<DayRangeItem> weekDays;
  final MedalCollection? medals;
  final int queuedMarksCount;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    isLoading,
    selectedDay,
    dayView,
    weekDays,
    medals,
    queuedMarksCount,
    errorMessage,
  ];

  const ServantNotebookState({
    required this.selectedDay,
    this.isLoading = false,
    this.weekDays = const [],
    this.queuedMarksCount = 0,
    this.dayView,
    this.medals,
    this.errorMessage,
  });

  ServantNotebookState copyWith({
    bool? isLoading,
    String? selectedDay,
    DayView? Function()? dayView,
    List<DayRangeItem>? weekDays,
    MedalCollection? Function()? medals,
    int? queuedMarksCount,
    String? Function()? errorMessage,
  }) => ServantNotebookState(
    isLoading: isLoading ?? this.isLoading,
    selectedDay: selectedDay ?? this.selectedDay,
    dayView: dayView != null ? dayView() : this.dayView,
    weekDays: weekDays ?? this.weekDays,
    medals: medals != null ? medals() : this.medals,
    queuedMarksCount: queuedMarksCount ?? this.queuedMarksCount,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
