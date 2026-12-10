import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_item.freezed.dart';
part 'day_item.g.dart';

@freezed
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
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

  bool get isCheck => type == CoreItemType.check;

  bool get isCompleted => value >= target && target > 0;

  const DayItem({
    required this.key,
    required this.type,
    required this.target,
    required this.value,
    required this.core,
  });

  factory DayItem.fromJson(Json json) => _$DayItemFromJson(json);
}
