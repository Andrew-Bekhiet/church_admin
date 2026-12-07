import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class DayView extends Equatable {
  final String day;
  final bool editable;
  final List<DayItem> items;
  final bool complete;

  /// Progress after this day; `progress.streakMilestone` is set when the
  /// mark that answered it made the streak reach a milestone.
  final ProgressSnapshot progress;

  @override
  List<Object?> get props => [
    day,
    editable,
    items,
    complete,
    progress,
  ];

  const DayView({
    required this.day,
    required this.editable,
    required this.items,
    required this.complete,
    required this.progress,
  });

  factory DayView.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final rawProgress = json['progress'];

    return DayView(
      day: json['day']?.toString() ?? '',
      editable: json['editable'] == true,
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(DayItem.fromJson)
                .toList()
          : const [],
      complete: json['complete'] == true,
      progress: rawProgress is Map<String, dynamic>
          ? ProgressSnapshot.fromJson(rawProgress)
          : ProgressSnapshot.fromJson(const {}),
    );
  }

  DayView withOptimisticMark(String itemKey, int value) => DayView(
    day: day,
    editable: editable,
    items: [
      for (final item in items)
        if (item.key == itemKey)
          item.copyWith(value: value.clamp(0, item.target))
        else
          item,
    ],
    complete: complete,
    progress: progress,
  );
}
