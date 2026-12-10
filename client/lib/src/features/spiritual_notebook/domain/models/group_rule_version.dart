import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// The items of a class's or service's rule from [effectiveDate] on.
class GroupRuleVersion extends Equatable {
  final String effectiveDate;
  final List<RuleWeekday> weekdays;

  /// Its own kind, which decides the days it is in force; none from a Core
  /// that does not say, where the rule's own kind stands.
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

  @override
  List<Object?> get props => [effectiveDate, weekdays, mode, setByName];

  const GroupRuleVersion({
    required this.effectiveDate,
    required this.weekdays,
    this.mode,
    this.setByName,
  });

  factory GroupRuleVersion.fromJson(Map<String, dynamic> json) {
    final rawWeekdays = json['weekdays'];
    final rawMode = json['mode']?.toString();

    return GroupRuleVersion(
      effectiveDate: json['effective_date']?.toString() ?? '',
      weekdays: rawWeekdays is List
          ? rawWeekdays
                .whereType<Map<String, dynamic>>()
                .map(RuleWeekday.fromJson)
                .toList()
          : const [],
      mode: rawMode == null ? null : GroupRuleMode.fromWire(rawMode),
      setByName: json['set_by_name']?.toString(),
    );
  }
}
