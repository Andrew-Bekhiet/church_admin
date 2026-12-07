import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantNotebookState extends Equatable {
  final bool isLoading;
  final String selectedDay;
  final DayView? dayView;
  final List<DayRangeItem> weekDays;
  final MedalCollection? medals;
  final int queuedMarksCount;

  /// Why the day could not be loaded; shown in place of the day.
  final String? loadError;

  /// The latest thing to tell the servant once.
  final ServantNotice? notice;

  @override
  List<Object?> get props => [
    isLoading,
    selectedDay,
    dayView,
    weekDays,
    medals,
    queuedMarksCount,
    loadError,
    notice,
  ];

  const ServantNotebookState({
    required this.selectedDay,
    this.isLoading = false,
    this.weekDays = const [],
    this.queuedMarksCount = 0,
    this.dayView,
    this.medals,
    this.loadError,
    this.notice,
  });

  ServantNotebookState copyWith({
    bool? isLoading,
    String? selectedDay,
    DayView? Function()? dayView,
    List<DayRangeItem>? weekDays,
    MedalCollection? Function()? medals,
    int? queuedMarksCount,
    String? Function()? loadError,
    ServantNotice? notice,
  }) => ServantNotebookState(
    isLoading: isLoading ?? this.isLoading,
    selectedDay: selectedDay ?? this.selectedDay,
    dayView: dayView != null ? dayView() : this.dayView,
    weekDays: weekDays ?? this.weekDays,
    medals: medals != null ? medals() : this.medals,
    queuedMarksCount: queuedMarksCount ?? this.queuedMarksCount,
    loadError: loadError != null ? loadError() : this.loadError,
    notice: notice ?? this.notice,
  );
}
