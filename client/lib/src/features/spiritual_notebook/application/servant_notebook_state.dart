import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/tree_watering.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:equatable/equatable.dart';

sealed class ServantNotebookState extends Equatable {
  /// The day the servant picked: the one shown once it has loaded.
  final String selectedDay;

  @override
  List<Object?> get props => [selectedDay];

  const ServantNotebookState({required this.selectedDay});
}

/// The first load of a day, with nothing to show yet.
final class ServantNotebookLoading extends ServantNotebookState {
  const ServantNotebookLoading({required super.selectedDay});
}

/// 403 `feature_disabled`: the notebook is off, so its way in is hidden.
final class ServantNotebookFeatureDisabled extends ServantNotebookState {
  const ServantNotebookFeatureDisabled({required super.selectedDay});
}

final class ServantNotebookLoadFailed extends ServantNotebookState {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  const ServantNotebookLoadFailed({
    required this.error,
    required super.selectedDay,
  });
}

/// A day of the servant's own notebook and the week strip.
class ServantNotebookLoaded extends ServantNotebookState {
  final DayView dayView;
  final List<DayRangeItem> weekDays;

  /// The Cairo day the week strip ends on, when this loaded.
  final CairoDay today;

  /// Marks kept offline, waiting for the network.
  final int queuedMarksCount;

  /// The latest drop a mark filled on this day; the tree drinks each time a
  /// new one comes.
  final TreeWatering? watering;

  /// Whether the day shown is the one picked; not while another day picked
  /// loads.
  bool get showsPickedDay => dayView.day == selectedDay;

  @override
  List<Object?> get props => [
    ...super.props,
    dayView,
    weekDays,
    today,
    queuedMarksCount,
    watering,
  ];

  const ServantNotebookLoaded({
    required this.dayView,
    required this.weekDays,
    required this.today,
    required super.selectedDay,
    this.queuedMarksCount = 0,
    this.watering,
  });

  ServantNotebookLoaded.from(ServantNotebookLoaded loaded)
    : this(
        selectedDay: loaded.selectedDay,
        dayView: loaded.dayView,
        weekDays: loaded.weekDays,
        today: loaded.today,
        queuedMarksCount: loaded.queuedMarksCount,
        watering: loaded.watering,
      );

  ServantNotebookLoaded copyWith({
    DayView? dayView,
    List<DayRangeItem>? weekDays,
    int? queuedMarksCount,
    TreeWatering? watering,
  }) => ServantNotebookLoaded(
    selectedDay: selectedDay,
    dayView: dayView ?? this.dayView,
    weekDays: weekDays ?? this.weekDays,
    today: today,
    queuedMarksCount: queuedMarksCount ?? this.queuedMarksCount,
    watering: watering ?? this.watering,
  );
}

/// Another day, or the same one again, is loading: the shown day stays
/// until it comes.
final class ServantNotebookReloading extends ServantNotebookLoaded {
  ServantNotebookReloading.of(
    ServantNotebookLoaded loaded, {
    required super.selectedDay,
  }) : super(
         dayView: loaded.dayView,
         weekDays: loaded.weekDays,
         today: loaded.today,
         queuedMarksCount: loaded.queuedMarksCount,
         watering: loaded.watering,
       );

  /// The shown day changed and still loading what was picked.
  @override
  ServantNotebookReloading copyWith({
    DayView? dayView,
    List<DayRangeItem>? weekDays,
    int? queuedMarksCount,
    TreeWatering? watering,
  }) => ServantNotebookReloading.of(
    super.copyWith(
      dayView: dayView,
      weekDays: weekDays,
      queuedMarksCount: queuedMarksCount,
      watering: watering,
    ),
    selectedDay: selectedDay,
  );
}

/// Something to tell the servant once, over the shown day.
final class ServantNotebookNotified extends ServantNotebookLoaded {
  final ServantNotice notice;

  @override
  List<Object?> get props => [...super.props, notice];

  ServantNotebookNotified.from(super.loaded, this.notice) : super.from();
}
