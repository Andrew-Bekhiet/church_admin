import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_weekday.freezed.dart';
part 'rule_weekday.g.dart';

@coreModel
@coreFromJson
class RuleWeekday with _$RuleWeekday {
  @JsonKey(defaultValue: 0)
  final int weekday;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <RuleItem>[])
  final List<RuleItem> items;

  const RuleWeekday({
    required this.weekday,
    required this.items,
  });

  factory RuleWeekday.fromJson(Json json) => _$RuleWeekdayFromJson(json);

  Map<String, dynamic> toWriteJson() => {
    'weekday': weekday,
    'items': [for (final item in items) item.toWriteJson()],
  };
}
