import 'dart:math';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// One item of a rule with the weekdays that have it. The item may differ by
/// day, in its target or in what raised it.
class GroupedRuleItem extends Equatable {
  /// Never empty.
  final Map<int, RuleItem> itemByDay;

  RuleItem get first => itemByDay.values.first;

  String get key => first.key;

  Set<int> get days => itemByDay.keys.sorted((a, b) => a.compareTo(b)).toSet();

  /// None when it differs by day.
  int? get target {
    final targets = _targets;

    return targets.length == 1 ? targets.first : null;
  }

  String get daysInWords => switch (days) {
    final days when days.length == RuleWeek.daysPerWeek => 'كل يوم',
    final days when const SetEquality<int>().equals(days, RuleWeek.workWeek) =>
      'أيام الأسبوع',
    final days when const SetEquality<int>().equals(days, RuleWeek.weekend) =>
      'الويك إند',
    final days => days.map(NotebookItemCatalog.shortWeekdayLabel).join('، '),
  };

  /// One number, or the least and the most when it differs by day.
  String get targetInWords => switch (target) {
    final target? => target.inArabicDigits,
    null =>
      '${_targets.reduce(min).inArabicDigits} لـ '
          '${_targets.reduce(max).inArabicDigits}',
  };

  Set<int> get _targets => {for (final item in itemByDay.values) item.target};

  @override
  List<Object?> get props => [itemByDay];

  const GroupedRuleItem(this.itemByDay);
}
