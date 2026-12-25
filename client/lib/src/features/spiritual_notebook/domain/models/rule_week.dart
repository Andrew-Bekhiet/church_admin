import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// A rule's seven weekdays, as the Core keeps them. An edit touches the
/// edited item alone, so what nobody edited is written back as it was read.
class RuleWeek extends Equatable {
  static const int daysPerWeek = 7;
  static const Set<int> everyDay = {0, 1, 2, 3, 4, 5, 6};

  /// Sunday to Thursday.
  static const Set<int> workWeek = {0, 1, 2, 3, 4};

  /// Friday and Saturday.
  static const Set<int> weekend = {5, 6};

  /// Seven days, Sunday first.
  final List<RuleWeekday> weekdays;

  /// Each item once, in the order the week first has them.
  List<GroupedRuleItem> get items {
    final keys = {
      for (final day in weekdays)
        for (final item in day.items) item.key,
    };

    return [
      for (final key in keys)
        GroupedRuleItem({
          for (final day in weekdays)
            if (day.items.firstWhereOrNull((item) => item.key == key)
                case final item?)
              day.weekday: item,
        }),
    ];
  }

  @override
  List<Object?> get props => [weekdays];

  const RuleWeek._(this.weekdays);

  /// A day [weekdays] leaves out is empty.
  factory RuleWeek.of(List<RuleWeekday> weekdays) => RuleWeek._([
    for (int day = 0; day < daysPerWeek; day++)
      weekdays.firstWhereOrNull((weekday) => weekday.weekday == day) ??
          RuleWeekday(weekday: day, items: const []),
  ]);

  GroupedRuleItem? itemWith(String key) =>
      items.firstWhereOrNull((grouped) => grouped.key == key);

  RuleWeek withEdit(RuleItem item, RuleItemEdit edit) =>
      edit.applyTo(this, item);

  /// [item] on [days] and on no other day. A day that has it keeps it in its
  /// place, at its own target unless [target] is given.
  RuleWeek withItemOn(RuleItem item, Set<int> days, {int? target}) => _eachDay(
    (day) => days.contains(day.weekday)
        ? _withItem(day.items, item.own, target)
        : _without(day.items, item.key),
  );

  RuleWeek withoutItem(String key) =>
      _eachDay((day) => _without(day.items, key));

  /// The weekdays as a rule that starts on [day] sends them: a new reading
  /// counts its chapters from that day.
  List<RuleWeekday> startingOn(CairoDay day) => _eachDay(
    (weekday) => [
      for (final item in weekday.items) item.withReadingStart(day.wire),
    ],
  ).weekdays;

  RuleWeek _eachDay(List<RuleItem> Function(RuleWeekday day) itemsOf) =>
      RuleWeek._([
        for (final day in weekdays)
          RuleWeekday(weekday: day.weekday, items: itemsOf(day)),
      ]);

  List<RuleItem> _withItem(List<RuleItem> items, RuleItem item, int? target) {
    if (items.none((held) => held.key == item.key)) {
      return [...items, item.withTargetWithinLimits(target ?? item.target)];
    }
    if (target == null) return items;

    return [
      for (final held in items)
        if (held.key == item.key) held.withTargetWithinLimits(target) else held,
    ];
  }

  List<RuleItem> _without(List<RuleItem> items, String key) => [
    for (final held in items)
      if (held.key != key) held,
  ];
}
