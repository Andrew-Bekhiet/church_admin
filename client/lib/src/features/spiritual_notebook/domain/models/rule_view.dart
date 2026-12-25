import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

part 'rule_view.freezed.dart';
part 'rule_view.g.dart';

@coreModel
@coreFromJson
class RuleView with _$RuleView {
  static const String _locale = 'ar_EG';
  static const String _nameless = '؟';

  /// [key] of the rule's `set_by`.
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
              item.source?.kind == RuleSource.cohort &&
              item.source?.ruleId != fullRuleSource?.ruleId,
        ),
  ).length;

  /// The items classes' and services' rules put in his rule, each once, in
  /// the order the week first has them.
  List<RuleItem> get groupItems => EqualitySet<RuleItem>.from(
    EqualityBy<RuleItem, String>((item) => item.key),
    weekdays
        .expand((day) => day.items)
        .where((item) => item.source?.kind == RuleSource.cohort),
  ).toList();

  /// Whether a class's or service's `replace` rule is his full rule.
  bool get isGroupRuleFull => fullRuleSource?.kind == RuleSource.cohort;

  /// The rule without what a class's or service's rule puts in it, each
  /// item at its own target: what a change to his own rule starts from. When a class's or service's
  /// `replace` rule is his full rule, he has none of his own: it starts from
  /// the program's items on every day.
  RuleView get ownPart => RuleView(
    source: source,
    setByKind: setByKind,
    setByName: setByName,
    effectiveDate: effectiveDate,
    weekdays: isGroupRuleFull
        ? [
            for (int day = 0; day < RuleWeek.daysPerWeek; day++)
              RuleWeekday(weekday: day, items: offeredItems),
          ]
        : [
            for (final day in weekdays)
              RuleWeekday(
                weekday: day.weekday,
                items: [
                  for (final item in day.items)
                    if (item.source?.kind != RuleSource.cohort) item.own,
                ],
              ),
          ],
    offeredItems: offeredItems,
    upcoming: upcoming,
    fullRuleSource: fullRuleSource,
    groupRules: groupRules,
  );

  /// «وبندين زيادة»; none when nothing is added.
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

  String? get _namedSetter =>
      [
            setByName,
            fullRuleSource?.setByName,
          ].nonNulls
          .map((name) => name.trim())
          .firstWhereOrNull(
            (name) => name.isNotEmpty,
          );

  String? get _sinceInWords => switch (effectiveDate) {
    final date? => 'من يوم: ${date.leftToRightDate}',
    null => null,
  };

  const RuleView({
    required this.source,
    required this.setByKind,
    required this.weekdays,
    required this.offeredItems,
    this.groupRules = const [],
    this.setByName,
    this.effectiveDate,
    this.upcoming,
    this.fullRuleSource,
  });

  factory RuleView.fromJson(Json json) => _$RuleViewFromJson(json);

  String headerTitle({required String displayName, required bool ownRule}) =>
      switch (_namedSetter) {
        final name? when ownRule => 'قانونك من $name',
        _ => displayName,
      };

  String headerLetter({required String displayName, required bool ownRule}) {
    final named = (ownRule ? _namedSetter : null) ?? displayName.trim();

    return switch (named.runes.firstOrNull) {
      final rune? => String.fromCharCode(rune),
      null => _nameless,
    };
  }

  /// The line under [headerTitle], which leaves out a setter the title has
  /// already named; none when there is nothing left to say.
  String? headerDetailInWords({required bool ownRule}) {
    final detail = ownRule && _namedSetter != null
        ? _sinceInWords ?? ''
        : setByInWords(ownRule: ownRule);

    return detail.isEmpty ? null : detail;
  }

  /// Who set it and from which day («حطّه أبونا مينا · من يوم: …»). A rule of
  /// the program reads «من البرنامج». An account the Core cannot name names
  /// no one: his own rule ([ownRule]) then reads «شخصي», as the own-profile
  /// route never names the account in `set_by`; a member's rule shows only
  /// the day.
  String setByInWords({required bool ownRule}) => [
    ?switch (this) {
      RuleView(setByName: final name?) when name.trim().isNotEmpty =>
        'حطّه $name',
      RuleView(setByKind: 'program') => 'من البرنامج',
      _ when ownRule => 'شخصي',
      _ => null,
    },
    ?_sinceInWords,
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
