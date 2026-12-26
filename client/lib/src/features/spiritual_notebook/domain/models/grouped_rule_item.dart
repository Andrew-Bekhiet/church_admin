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

  String get daysInWords =>
      WeekdaySet.values
          .firstWhereOrNull(
            (set) => const SetEquality<int>().equals(days, set.days),
          )
          ?.label ??
      days.map(NotebookItemCatalog.shortWeekdayLabel).join('، ');

  /// One number, or the least and the most when it differs by day.
  String get targetInWords => switch (target) {
    final target? => target.inArabicDigits,
    null =>
      '${_targets.reduce(min).inArabicDigits} لـ '
          '${_targets.reduce(max).inArabicDigits}',
  };

  /// Each of its targets with the days that have it.
  List<String> get targetsWithDaysInWords => [
    for (final part in splitBy((item) => item.target))
      '${part.targetInWords}: ${part.daysInWords}',
  ];

  /// What its target counts, said of the most when it differs by day.
  String? get unitInWords =>
      NotebookItemCatalog.unitFor(key, count: _targets.reduce(max));

  Set<int> get _targets => {for (final item in itemByDay.values) item.target};

  @override
  List<Object?> get props => [itemByDay];

  const GroupedRuleItem(this.itemByDay);

  /// One part for each answer of [valueOf], leaving out the days it has none
  /// for.
  List<GroupedRuleItem> splitBy(Object? Function(RuleItem item) valueOf) => [
    for (final MapEntry(key: value, value: days)
        in itemByDay.entries.groupListsBy((day) => valueOf(day.value)).entries)
      if (value != null) GroupedRuleItem(Map.fromEntries(days)),
  ];
}
