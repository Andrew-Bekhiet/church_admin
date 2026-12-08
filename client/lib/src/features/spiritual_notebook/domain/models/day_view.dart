import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class DayView extends Equatable {
  final String day;
  final bool editable;
  final List<DayItem> items;
  final bool complete;

  /// Progress after this day; `progress.streakMilestone` is set when the
  /// mark that answered it made the streak reach a milestone.
  final ProgressSnapshot progress;

  /// The day's water: the items the program marks `core`, which keep the
  /// streak and water the tree (باكر، الكتاب، النوم in the servant program).
  List<DayItem> get waterItems => items.where((item) => item.core).toList();

  /// The counted items besides the water (صلاة يسوع، الميطانيات).
  List<DayItem> get counterItems =>
      items.where((item) => !item.core && !item.isCheck).toList();

  /// The items done or not besides the water: the other prayers, fasting.
  List<DayItem> get checkItems =>
      items.where((item) => !item.core && item.isCheck).toList();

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

  /// Whether [itemKey] is a drop of the water that is full here and was not
  /// in [before]: the mark between them filled it.
  bool fillsDrop(String itemKey, {required DayView before}) =>
      switch ((_itemWithKey(itemKey), before._itemWithKey(itemKey))) {
        (DayItem(core: true, isCompleted: true), final DayItem? earlier) =>
          !(earlier?.isCompleted ?? false),
        _ => false,
      };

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

  DayItem? _itemWithKey(String itemKey) =>
      items.firstWhereOrNull((item) => item.key == itemKey);
}
