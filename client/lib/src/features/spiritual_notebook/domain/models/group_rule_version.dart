import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

part 'group_rule_version.freezed.dart';
part 'group_rule_version.g.dart';

/// The items of a class's or service's rule from [effectiveDate] on.
@coreModel
@coreFromJson
class GroupRuleVersion with _$GroupRuleVersion {
  static const String _locale = 'ar_EG';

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

  String? get countsInWords {
    final counted = RuleWeek.of(weekdays).items;
    final questions = counted
        .where((item) => item.onFirstDay.isQuestion)
        .length;
    final items = counted.length - questions;
    final parts = [
      if (items > 0)
        Intl.plural(
          items,
          one: 'بند واحد',
          two: 'بندين',
          few: '${items.inArabicDigits} بنود',
          other: '${items.inArabicDigits} بند',
          locale: _locale,
        ),
      if (questions > 0)
        Intl.plural(
          questions,
          one: 'سؤال واحد',
          two: 'سؤالين',
          few: '${questions.inArabicDigits} أسئلة',
          other: '${questions.inArabicDigits} سؤال',
          locale: _locale,
        ),
    ];

    return parts.isEmpty ? null : parts.join('، ');
  }

  const GroupRuleVersion({
    required this.effectiveDate,
    required this.weekdays,
    this.mode,
    this.setByName,
  });

  factory GroupRuleVersion.fromJson(Json json) =>
      _$GroupRuleVersionFromJson(json);
}
