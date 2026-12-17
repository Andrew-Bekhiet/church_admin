import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'group_rule_version.freezed.dart';
part 'group_rule_version.g.dart';

/// The items of a class's or service's rule from [effectiveDate] on.
@coreModel
@coreFromJson
class GroupRuleVersion with _$GroupRuleVersion {
  @JsonKey(defaultValue: '')
  final String effectiveDate;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <RuleWeekday>[])
  final List<RuleWeekday> weekdays;

  /// Its own kind, which decides the days it is in force; none from a Core
  /// that does not say, where the rule's own kind stands.
  @JsonKey(unknownEnumValue: GroupRuleMode.add)
  final GroupRuleMode? mode;

  /// Who wrote this version.
  final String? setByName;

  /// Its items in one line, each once, in the order the week first has them
  /// («صلاة قبل الأكل، أعمال الرسل (إصحاح في اليوم)»); empty when it has
  /// none.
  String get itemsInOneLine => EqualitySet<RuleItem>.from(
    EqualityBy<RuleItem, String>((item) => item.key),
    weekdays.expand((day) => day.items),
  ).map((item) => item.summary).join('، ');

  const GroupRuleVersion({
    required this.effectiveDate,
    required this.weekdays,
    this.mode,
    this.setByName,
  });

  factory GroupRuleVersion.fromJson(Json json) =>
      _$GroupRuleVersionFromJson(json);
}
