import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_outside_dates.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// A rule's seven weekdays, as the Core keeps them. An edit touches the
/// edited item alone, so what nobody edited is written back as it was read.
class RuleWeek extends Equatable {
  /// Seven days, Sunday first.
  final List<RuleWeekday> weekdays;

  /// Each item once, in the order the week first has them.
  List<RuleItemByDay> get items {
    final keys = {
      for (final day in weekdays)
        for (final item in day.items) item.key,
    };

    return [
      for (final key in keys)
        RuleItemByDay({
          for (final day in weekdays)
            if (day.items.firstWhereOrNull((item) => item.key == key)
                case final item?)
              CoreWeekday.values[day.weekday]: item,
        }),
    ];
  }

  List<HeldRuleEntry> get entries => [
    for (final grouped in items) HeldRuleEntry(grouped),
  ];

  List<Map<String, Json>> get _writesByDay => [
    for (final day in weekdays)
      {for (final item in day.items) item.key: item.toWriteJson()},
  ];

  @override
  List<Object?> get props => [weekdays];

  const RuleWeek._(this.weekdays);

  /// A day [weekdays] leaves out is empty.
  factory RuleWeek.of(List<RuleWeekday> weekdays) => RuleWeek._([
    for (final day in CoreWeekday.values)
      weekdays.firstWhereOrNull((weekday) => weekday.weekday == day.number) ??
          RuleWeekday(weekday: day.number, items: const []),
  ]);

  /// Whether it asks a question [saved] has no item for.
  bool addsQuestionTo(RuleWeek saved) => items.any(
    (grouped) =>
        grouped.onFirstDay.question != null &&
        saved.itemWith(grouped.key) == null,
  );

  /// Whether a save of each writes the same, in whatever order a day has it.
  bool writesSameAs(RuleWeek other) =>
      const DeepCollectionEquality().equals(_writesByDay, other._writesByDay);

  /// The names of the items [sent] has on fewer days than this week.
  List<String> namesLeftOutOf(RuleWeek sent) => [
    for (final grouped in items)
      if (sent.itemWith(grouped.key)?.days.length != grouped.days.length)
        grouped.whole.nameInRule,
  ];

  RuleItemByDay? itemWith(String key) =>
      items.firstWhereOrNull((grouped) => grouped.key == key);

  /// The first date chosen by day that a rule from [startsOn] to [endsOn]
  /// would never show. A date [saved] holds may be before the first day, or
  /// after [savedEndsOn], the last day the rule already had.
  VersesOutsideDates? firstVersesOutside({
    required RuleWeek saved,
    required CairoDay startsOn,
    CairoDay? endsOn,
    CairoDay? savedEndsOn,
  }) => [
    for (final grouped in items)
      if (grouped.whole case final item)
        if (item.verses case DatedVerses(:final days))
          for (final passage in days)
            if (CairoDay.tryParseWire(passage.date) case final date?)
              if (endsOn != null &&
                  date.daysSince(endsOn) > 0 &&
                  !(savedEndsOn != null &&
                      date.daysSince(savedEndsOn) > 0 &&
                      saved._holdsDate(item.key, passage.date)))
                VersesOutsideDates(
                  itemName: item.nameInRule,
                  date: date,
                  isAfterEnd: true,
                )
              else if (date.daysSince(startsOn) < 0 &&
                  !saved._holdsDate(item.key, passage.date))
                VersesOutsideDates(
                  itemName: item.nameInRule,
                  date: date,
                  isAfterEnd: false,
                ),
  ].firstOrNull;

  bool _holdsDate(String key, String date) =>
      switch (itemWith(key)?.whole.verses) {
        DatedVerses(:final days) => days.any((passage) => passage.date == date),
        _ => false,
      };

  /// What [day] has; the whole week when no day is picked.
  List<HeldRuleEntry> entriesOn(CoreWeekday? day) => day == null
      ? entries
      : [
          for (final grouped in items)
            if (grouped.itemByDay[day] case final item?)
              HeldRuleEntry.onDay(day, item),
        ];

  /// What an editor shows: each of [offered], in the rule or not, then what
  /// the rule holds besides.
  List<RuleEntry> entriesWith(Iterable<RuleItem> offered) {
    final held = {for (final grouped in items) grouped.key: grouped};
    final offeredKeys = {for (final item in offered) item.key};

    return [
      for (final item in offered)
        switch (held[item.key]) {
          final grouped? => HeldRuleEntry(grouped),
          null => OfferedRuleEntry(item),
        },
      for (final grouped in held.values)
        if (!offeredKeys.contains(grouped.key)) HeldRuleEntry(grouped),
    ];
  }

  /// What an editor shows for this draft: what [asRead], the week as it was
  /// opened, or else [savedWeek], the one the Core holds, has stays listed when
  /// the draft removes it, so it can be brought back.
  List<RuleEntry> entriesAsDraftOf(
    RuleWeek asRead, {
    required Iterable<RuleItem> offered,
    RuleWeek? savedWeek,
  }) => [
    for (final entry in entriesWith(
      {
        for (final item in offered) item.key: item,
        for (final held in asRead.items) held.key: held.whole,
      }.values,
    ))
      ?switch ((
        entry,
        asRead.itemWith(entry.item.key) ?? savedWeek?.itemWith(entry.item.key),
      )) {
        (OfferedRuleEntry(), final wasHeld?) => RemovedRuleEntry(wasHeld),
        (HeldRuleEntry(:final held), final wasHeld)
            when !const SetEquality<CoreWeekday>().equals(
              held.days,
              (savedWeek?.itemWith(held.key) ?? wasHeld)?.days,
            ) =>
          HeldRuleEntry(held.withoutLastDay()),
        // A question or verses never saved are not listed once taken out.
        (
          OfferedRuleEntry(
            item: RuleItem(question: _?) || RuleItem(verses: _?),
          ),
          _,
        ) =>
          null,
        _ => entry,
      },
  ];

  /// A day that has [edit]'s item keeps it in its place.
  RuleWeek withEdit(RuleItemEdit edit) => switch (edit) {
    SetRuleItem(:final item, :final days, :final target) => _onDays(
      _asHeld(item),
      days ?? itemWith(item.key)?.days ?? const {},
      target,
    ),

    RemoveRuleItem(:final item) => _eachDay(
      (day) => _without(day.items, item.key),
    ),

    SetRuleQuestion(:final item, :final question, :final days) => withEdit(
      SetRuleItem(item, days),
    ).withQuestion(item.key, question),

    SetRuleVerses(:final item, :final verses, :final days) => _withVerses(
      item,
      verses,
      days,
    ),
  };

  /// The same on every day: the Core refuses a key that asks two things.
  RuleWeek withQuestion(String key, RuleQuestion question) => _eachDay(
    (day) => [
      for (final item in day.items)
        if (item.key == key)
          item.copyWith(question: question, title: question.text)
        else
          item,
    ],
  );

  /// Without what [ruleWeekdays] holds on the same day, other than his own
  /// items: the Core refuses the whole of an own part that repeats one.
  RuleWeek withoutItemsHeldBy(List<RuleWeekday> ruleWeekdays) {
    final held = {
      for (final day in ruleWeekdays)
        for (final item in day.items)
          if (!item.isOwn) (day.weekday, item.key),
    };

    return _eachDay(
      (day) => [
        for (final item in day.items)
          if (!held.contains((day.weekday, item.key))) item,
      ],
    );
  }

  RuleWeek withoutOwnItems() => _eachDay(
    (day) => [
      for (final item in day.items)
        if (!item.isOwn) item,
    ],
  );

  /// A reading that has started keeps its first day.
  RuleWeek withNewReadingsStartingOn(CairoDay day) => _eachDay(
    (weekday) => [
      for (final item in weekday.items) item.withReadingStart(day.wire),
    ],
  );

  RuleWeek withSplitsStartingOn(CairoDay day) => _eachDay(
    (weekday) => [
      for (final item in weekday.items) item.withSplitStart(day.wire),
    ],
  );

  RuleWeek _eachDay(List<RuleItem> Function(RuleWeekday day) itemsOf) =>
      RuleWeek._([
        for (final day in weekdays)
          RuleWeekday(weekday: day.weekday, items: itemsOf(day)),
      ]);

  // A key asks or shows one thing all week, or the Core refuses the rule.
  RuleItem _asHeld(RuleItem item) => switch (itemWith(item.key)?.whole) {
    final held? => item.asHeldBy(held),
    null => item,
  };

  RuleWeek _onDays(RuleItem item, Set<CoreWeekday> chosen, int? target) {
    final days = chosen.isEmpty
        ? chosen
        : item.verses?.weekdaysAmong(
                chosen,
                held: itemWith(item.key)?.days ?? const {},
              ) ??
              chosen;

    return _eachDay((day) {
      final weekday = CoreWeekday.values[day.weekday];

      return days.contains(weekday)
          ? _withItem(day.items, item.onWeekday(weekday).own, target)
          : _without(day.items, item.key);
    });
  }

  RuleWeek _withVerses(
    RuleItem item,
    RuleVerses chosen,
    Set<CoreWeekday> days,
  ) {
    final held = itemWith(item.key);
    final verses = chosen.keepingStartOf((held?.onFirstDay ?? item).verses);
    final edited = (held?.whole ?? item).withVerses(verses);
    final placed = verses.weekdaysAmong(days, held: held?.days ?? const {});

    return _eachDay((day) {
      final weekday = CoreWeekday.values[day.weekday];

      return placed.contains(weekday)
          ? _withVersesOn(day, edited.onWeekday(weekday))
          : _without(day.items, item.key);
    });
  }

  List<RuleItem> _withVersesOn(RuleWeekday day, RuleItem edited) => [
    for (final held in _withItem(day.items, edited.own, null))
      if (held.key == edited.key) held.takingVersesOf(edited) else held,
  ];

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
