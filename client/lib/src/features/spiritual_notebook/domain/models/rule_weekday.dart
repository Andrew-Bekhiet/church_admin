import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_weekday.freezed.dart';
part 'rule_weekday.g.dart';

@coreModel
@coreFromAndToJson
class RuleWeekday with _$RuleWeekday {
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
