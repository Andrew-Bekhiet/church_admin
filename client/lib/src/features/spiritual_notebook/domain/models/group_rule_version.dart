import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// The items of a class's or service's rule from [effectiveDate] on.
class GroupRuleVersion extends Equatable {
  final String effectiveDate;
  final List<RuleWeekday> weekdays;

  @override
  List<Object?> get props => [effectiveDate, weekdays];

  const GroupRuleVersion({
    required this.effectiveDate,
    required this.weekdays,
  });

  factory GroupRuleVersion.fromJson(Map<String, dynamic> json) {
    final rawWeekdays = json['weekdays'];

    return GroupRuleVersion(
      effectiveDate: json['effective_date']?.toString() ?? '',
      weekdays: rawWeekdays is List
          ? rawWeekdays
                .whereType<Map<String, dynamic>>()
                .map(RuleWeekday.fromJson)
                .toList()
          : const [],
    );
  }
}
