import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// One item of a rule with the weekdays that have it. The item may differ by
/// day, in its target or in what raised it.
class RuleItemByDay extends Equatable {
  /// Never empty.
  final Map<CoreWeekday, RuleItem> itemByDay;

  RuleItem get onFirstDay => itemByDay.values.first;

  String get key => onFirstDay.key;

  /// The item with what all its days hold: verses by day are cut over the
  /// weekdays, and here have every date, in date order.
  RuleItem get whole => switch (onFirstDay.verses) {
    final DatedVerses verses => onFirstDay.copyWith(
      verses: verses.copyWith(
        days: [
          for (final item in itemByDay.values)
            if (item.verses case DatedVerses(:final days)) ...days,
        ].sortedBy((passage) => passage.date),
      ),
    ),
    _ => onFirstDay,
  };

  Set<CoreWeekday> get days =>
      itemByDay.keys.sortedBy<num>((day) => day.index).toSet();

  /// None when it differs by day.
  int? get commonTarget {
    final targets = this.targets;

    return targets.length == 1 ? targets.first : null;
  }

  Set<int> get targets => {for (final item in itemByDay.values) item.target};

  @override
  List<Object?> get props => [itemByDay];

  const RuleItemByDay(this.itemByDay);

  RuleItemByDay withoutLastDay() => RuleItemByDay({
    for (final MapEntry(key: day, value: item) in itemByDay.entries)
      day: item.copyWith(verses: item.verses?.withoutLastDay()),
  });

  RuleItemByDay withoutLastDayUpTo(CairoDay? end) => RuleItemByDay({
    for (final MapEntry(key: day, value: item) in itemByDay.entries)
      day: item.copyWith(verses: item.verses?.withoutLastDayUpTo(end)),
  });

  /// One part for each answer of [valueOf], leaving out the days it has none
  /// for.
  List<RuleItemByDay> splitByNonNull(
    Object? Function(RuleItem item) valueOf,
  ) => [
    for (final MapEntry(key: value, value: days)
        in itemByDay.entries.groupListsBy((day) => valueOf(day.value)).entries)
      if (value != null) RuleItemByDay(Map.fromEntries(days)),
  ];
}
