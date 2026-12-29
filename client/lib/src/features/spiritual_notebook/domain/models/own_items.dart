import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'own_items.freezed.dart';
part 'own_items.g.dart';

@coreModel
@coreFromJson
class OwnItems with _$OwnItems {
  /// False when it is off for him or he serves nowhere.
  @JsonKey(name: 'available', defaultValue: false)
  final bool isAvailable;

  final String? effectiveDate;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <RuleWeekday>[])
  final List<RuleWeekday> weekdays;

  /// The program items his rule does not have.
  @JsonKey(readValue: CoreJson.objects, defaultValue: <RuleItem>[])
  final List<RuleItem> offeredItems;

  const OwnItems({
    required this.isAvailable,
    required this.weekdays,
    required this.offeredItems,
    this.effectiveDate,
  });

  factory OwnItems.fromJson(Json json) => _$OwnItemsFromJson(json);
}
