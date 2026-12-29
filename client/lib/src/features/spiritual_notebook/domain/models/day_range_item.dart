import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_range_item.freezed.dart';
part 'day_range_item.g.dart';

@coreModel
@coreFromJson
class DayRangeItem with _$DayRangeItem {
  @JsonKey(defaultValue: '')
  final String day;

  @JsonKey(defaultValue: false)
  final bool complete;

  @JsonKey(defaultValue: false)
  final bool marked;

  const DayRangeItem({
    required this.day,
    required this.complete,
    required this.marked,
  });

  /// [view]'s day as the week strip shows it: complete as the Core says,
  /// marked once any of its items holds a value.
  DayRangeItem.of(DayView view)
    : this(
        day: view.day,
        complete: view.complete,
        marked: view.items.any((item) => item.value > 0),
      );

  factory DayRangeItem.fromJson(Json json) => _$DayRangeItemFromJson(json);
}
