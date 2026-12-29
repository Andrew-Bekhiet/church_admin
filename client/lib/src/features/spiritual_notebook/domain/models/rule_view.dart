import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reaching_group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_set_by_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

part 'rule_view.freezed.dart';
part 'rule_view.g.dart';

@coreModel
@coreFromJson
class RuleView with _$RuleView {
  static const String _locale = 'ar_EG';

  static Object? _inSetBy(Map<dynamic, dynamic> json, String key) =>
      CoreJson.object(json, 'set_by')[key];

  /// A source this version does not know is the stage's.
  @JsonKey(
    defaultValue: RuleSource.program,
    unknownEnumValue: RuleSource.program,
  )
  final RuleSource source;

  @JsonKey(name: 'kind', readValue: _inSetBy, defaultValue: 'program')
  final String setByKind;

  @JsonKey(name: 'name', readValue: _inSetBy)
  final String? setByName;

  final String? effectiveDate;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <RuleWeekday>[])
  final List<RuleWeekday> weekdays;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <RuleItem>[])
  final List<RuleItem> offeredItems;

  /// What the person added for himself, as a follower gets it: read only,
  /// never part of [weekdays] nor written back.
  @JsonKey(
    name: 'own_weekdays',
    readValue: CoreJson.objects,
    defaultValue: <RuleWeekday>[],
  )
  final List<RuleWeekday> ownItemsWeekdays;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final RuleView? upcoming;

  /// Where the person's full rule comes from: the program, his own or a
  /// class's or service's `replace` rule. None from a Core that does not say.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final ItemSource? fullRuleSource;

  /// The classes' and services' rules that reach the person.
  @JsonKey(readValue: CoreJson.objects, defaultValue: <ReachingGroupRule>[])
  final List<ReachingGroupRule> groupRules;

  /// How many items the classes' and services' rules put on top of his
  /// full rule, each counted once however many days have it.
  int get addedItemsCount => EqualitySet<RuleItem>.from(
    EqualityBy<RuleItem, String>((item) => item.key),
    weekdays
        .expand((day) => day.items)
        .where(
          (item) =>
              item.isFromGroupRule &&
              item.source?.ruleId != fullRuleSource?.ruleId,
        ),
  ).length;

  /// The items classes' and services' rules put in his rule, each once with
  /// its days, in the order the week first has them.
  List<HeldRuleEntry> get groupEntries => RuleWeek.of([
    for (final day in weekdays)
      RuleWeekday(
        weekday: day.weekday,
        items: [
          for (final item in day.items)
            if (item.isFromGroupRule) item,
        ],
      ),
  ]).entries;

  List<HeldRuleEntry> get ownEntries => RuleWeek.of(ownItemsWeekdays).entries;

  // An item is here once for each day that has it, as its days may come
  // from different rules.
  Iterable<RuleItem> get _groupItemsDayByDay =>
      weekdays.expand((day) => day.items).where((item) => item.isFromGroupRule);

  /// Whether a class's or service's `replace` rule is his full rule.
  bool get isGroupRuleFull => fullRuleSource?.kind == RuleSource.cohort;

  /// The week without what a class's or service's rule puts in it, each
  /// item at its own target: what a change to his own rule starts from. When a class's or service's
  /// `replace` rule is his full rule, he has none of his own: it starts from
  /// the program's items on every day.
  RuleWeek get ownPart => RuleWeek.of(
    isGroupRuleFull
        ? [
            for (final day in CoreWeekday.values)
              RuleWeekday(weekday: day.number, items: offeredItems),
          ]
        : [
            for (final day in weekdays)
              RuleWeekday(
                weekday: day.weekday,
                items: [
                  for (final item in day.items)
                    if (!item.isFromGroupRule &&
                        item.source?.kind != RuleSource.own)
                      item.own,
                ],
              ),
          ],
  );

  RuleSetByKind? get setBy => RuleSetByKind.maybeFromWire(setByKind);

  String? get _addedItemsInWords {
    final count = addedItemsCount;
    if (count == 0) return null;

    return Intl.plural(
      count,
      one: 'وبند زيادة',
      two: 'وبندين زيادة',
      few: 'و${count.inArabicDigits} بنود زيادة',
      other: 'و${count.inArabicDigits} بند زيادة',
      locale: _locale,
    );
  }

  /// Who set it, or set the class's or service's rule it comes from; none
  /// when nobody is named.
  String? get setterName => [setByName, fullRuleSource?.setByName].nonNulls
      .map((name) => name.trim())
      .firstWhereOrNull((name) => name.isNotEmpty);

  String? get sinceInWords => switch (effectiveDate) {
    final date? => 'من يوم: ${date.leftToRightDate}',
    null => null,
  };

  const RuleView({
    required this.source,
    required this.setByKind,
    required this.weekdays,
    required this.offeredItems,
    this.groupRules = const [],
    this.ownItemsWeekdays = const [],
    this.setByName,
    this.effectiveDate,
    this.upcoming,
    this.fullRuleSource,
  });

  factory RuleView.fromJson(Json json) => _$RuleViewFromJson(json);

  /// The coming rule's first day, when it has started by [day]; none while
  /// this one is in force.
  CairoDay? comingRuleSince(CairoDay day) =>
      switch (CairoDay.tryParseWire(upcoming?.effectiveDate)) {
        final since? when day.daysSince(since) >= 0 => since,
        _ => null,
      };

  /// The days' items his own may not repeat in a save dated [day]. Beside a
  /// coming rule, what classes and services hold now still counts.
  List<RuleWeekday> weekdaysHeldFrom(CairoDay day) {
    final next = upcoming;
    if (next == null || comingRuleSince(day) == null) return weekdays;

    return [
      ...next.weekdays,
      for (final held in weekdays)
        RuleWeekday(
          weekday: held.weekday,
          items: [
            for (final item in held.items)
              if (item.isFromGroupRule) item,
          ],
        ),
    ];
  }

  /// The rule in force on [day]: this one, or the coming one once it has
  /// started. A coming rule that lists no offered items takes this one's.
  RuleView ruleFrom(CairoDay day) => switch (upcoming) {
    final next? when comingRuleSince(day) != null =>
      next.offeredItems.isEmpty
          ? RuleView(
              source: next.source,
              setByKind: next.setByKind,
              setByName: next.setByName,
              effectiveDate: next.effectiveDate,
              weekdays: next.weekdays,
              offeredItems: offeredItems,
              ownItemsWeekdays: next.ownItemsWeekdays,
              upcoming: next.upcoming,
              fullRuleSource: next.fullRuleSource,
              groupRules: next.groupRules,
            )
          : next,
    _ => this,
  };

  /// A title true for all of [groupEntries], whose rules may be a class's and
  /// a service's.
  String groupItemsTitle({Iterable<CoreCohort> known = const []}) =>
      switch (_groupTags(known).toList()) {
        [final tag?] => tag,
        _ => 'من قوانين جماعية',
      };

  /// Whether [groupEntries] come from rules that are not all named alike.
  bool groupTagsDiffer({Iterable<CoreCohort> known = const []}) =>
      _groupTags(known).length > 1;

  Set<String?> _groupTags(Iterable<CoreCohort> known) => {
    for (final item in _groupItemsDayByDay)
      item.source?.tagInWords(known: known),
  };

  /// Who set it and from which day («حطّه أبونا مينا · من يوم: …»). A rule of
  /// the program reads «من البرنامج», never a class's or service's rule. An account the Core cannot name names
  /// no one: his own rule ([ownRule]) then reads «شخصي», as the own-profile
  /// route never names the account in `set_by`; a member's rule shows only
  /// the day.
  String setByInWords({required bool ownRule}) => [
    ?switch (this) {
      RuleView(setterName: final name?) => 'حطّه $name',
      RuleView(isGroupRuleFull: true) => null,
      RuleView(setBy: RuleSetByKind.program) => 'من البرنامج',
      _ when ownRule => 'شخصي',
      _ => null,
    },
    ?sinceInWords,
  ].join(' · ');

  /// What saving a rule of his own does while a class's or service's
  /// `replace` rule is his full rule («قانون فصل رابعة هو اللي ماشي
  /// دلوقتي. …»); none otherwise. [known] are the cohorts the app holds.
  String? ownRuleTakesOverInWords({Iterable<CoreCohort> known = const []}) =>
      switch (fullRuleSource?.ruleName(known: known)) {
        final rule? =>
          '$rule هو اللي ماشي دلوقتي. لو حفظت قانون شخصي، هيبقى هو اللي ماشي.',
        null => null,
      };

  /// Where his full rule comes from, who set it, and how many items are
  /// added on top («من قانون فصل رابعة، و٣ بنود زيادة»). [known] are the
  /// cohorts the app holds, which say whether a cohort is a class or a
  /// service. Commas part them: a «·» next to the count reads as «٠».
  String summaryInWords({Iterable<CoreCohort> known = const []}) => [
    fullRuleSource?.inWords(known: known) ?? source.label,
    ?_addedItemsInWords,
  ].join('، ');
}
