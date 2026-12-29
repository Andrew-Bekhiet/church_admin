import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_view.freezed.dart';
part 'day_view.g.dart';

@coreModel
@coreFromJson
class DayView with _$DayView {
  @JsonKey(defaultValue: '')
  final String day;

  @JsonKey(defaultValue: false)
  final bool editable;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <DayItem>[])
  final List<DayItem> items;

  @JsonKey(defaultValue: false)
  final bool complete;

  /// Progress after this day; `progress.streakMilestone` is set when the
  /// mark that answered it made the streak reach a milestone.
  @JsonKey(readValue: CoreJson.object)
  final ProgressSnapshot progress;

  /// The day's water: the items the program marks `core`, which keep the
  /// streak and water the tree (باكر، الكتاب، النوم in the servant program).
  List<DayItem> get waterItems =>
      items.where((item) => item.core && !item.isQuestion).toList();

  /// The counted items besides the water (صلاة يسوع، الميطانيات).
  List<DayItem> get counterItems => items
      .where(
        (item) => !item.core && !item.isCheck && !item.isQuestion,
      )
      .toList();

  /// The items done or not besides the water: the other prayers, fasting.
  /// A question is answered, never ticked.
  List<DayItem> get checkItems => items
      .where(
        (item) =>
            !item.core &&
            item.isCheck &&
            !item.isQuestion &&
            item.verses == null,
      )
      .toList();

  List<DayItem> get verseItems => items
      .where((item) => !item.core && item.isCheck && item.verses != null)
      .toList();

  List<DayItem> get questionItems =>
      items.where((item) => item.isQuestion).toList();

  Set<String> get answeredQuestionKeys => {
    for (final item in questionItems)
      if (item.answerState is! Unanswered) item.key,
  };

  const DayView({
    required this.day,
    required this.editable,
    required this.items,
    required this.complete,
    required this.progress,
  });

  factory DayView.fromJson(Json json) => _$DayViewFromJson(json);

  /// Whether [itemKey] is a drop of the water that is full here and was not
  /// in [before]: the mark between them filled it.
  bool fillsDrop(String itemKey, {required DayView before}) =>
      switch ((_itemWithKey(itemKey), before._itemWithKey(itemKey))) {
        (DayItem(core: true, isCompleted: true), final DayItem? earlier) =>
          !(earlier?.isCompleted ?? false),
        _ => false,
      };

  /// Whether this day, the Core's answer to a mark of [itemKey], is older
  /// than [kept]: [kept] already holds what that mark set, so the Core wrote
  /// it after the mark, yet differs on another item. The Core takes a day's
  /// marks one at a time and answers a mark sent again with the day it
  /// first wrote, so this holds for such an answer too.
  bool isOlderAnswerThan(DayView kept, {required String itemKey}) =>
      !kept.lacksMarkOf(this, itemKey: itemKey) &&
      !const ListEquality<DayItem>().equals(kept.items, items);

  /// Whether this day lacks what a mark of [itemKey] set on [answer], the
  /// Core's answer to it: it was read before the mark was written. A day
  /// other than [answer]'s lacks nothing of it.
  bool lacksMarkOf(DayView answer, {required String itemKey}) =>
      day == answer.day &&
      _itemWithKey(itemKey) != answer._itemWithKey(itemKey);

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
