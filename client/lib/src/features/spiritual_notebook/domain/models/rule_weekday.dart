import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_weekday.freezed.dart';
part 'rule_weekday.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(fieldRename: FieldRename.snake)
class RuleWeekday with _$RuleWeekday {
  /// [items] as the Core takes them in a written rule.
  static List<Json> _itemsToWrite(List<RuleItem> items) => [
    for (final item in items) item.toWriteJson(),
  ];

  @JsonKey(defaultValue: 0)
  final int weekday;

  @JsonKey(
    readValue: CoreJson.objects,
    defaultValue: <RuleItem>[],
    toJson: _itemsToWrite,
  )
  final List<RuleItem> items;

  const RuleWeekday({
    required this.weekday,
    required this.items,
  });

  factory RuleWeekday.fromJson(Json json) => _$RuleWeekdayFromJson(json);

  /// The weekday as the Core takes it in a written rule.
  Json toWriteJson() => _$RuleWeekdayToJson(this);
}
