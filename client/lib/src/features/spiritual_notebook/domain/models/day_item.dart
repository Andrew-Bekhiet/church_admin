import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_item.freezed.dart';
part 'day_item.g.dart';

@freezed
@coreFromJson
class DayItem with _$DayItem {
  @JsonKey(defaultValue: '')
  final String key;

  /// An absent type is a check; a type this version does not know counts,
  /// as the Core may add types.
  @JsonKey(
    defaultValue: CoreItemType.check,
    unknownEnumValue: CoreItemType.count,
  )
  final CoreItemType type;

  @JsonKey(defaultValue: 1)
  final int target;

  @JsonKey(defaultValue: 0)
  final int value;

  @JsonKey(defaultValue: false)
  final bool core;

  /// A free item's title, which the program does not name.
  final String? title;

  /// A reading's chapters for this day.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final ReadingSpec? reading;

  /// Who put the item in the day's rule; none from a Core that does not say.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final ItemSource? source;

  bool get isCheck => type == CoreItemType.check;

  bool get isCompleted => value >= target && target > 0;

  const DayItem({
    required this.key,
    required this.type,
    required this.target,
    required this.value,
    required this.core,
    this.title,
    this.reading,
    this.source,
  });

  factory DayItem.fromJson(Json json) => _$DayItemFromJson(json);
}
