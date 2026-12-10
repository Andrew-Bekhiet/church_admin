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

  /// The rule without what a class's or service's rule puts in it: what a
  /// change to his own rule starts from.
  RuleView get ownPart => RuleView(
    source: source,
    setByKind: setByKind,
    setByName: setByName,
    effectiveDate: effectiveDate,
    weekdays: [
      for (final day in weekdays)
        RuleWeekday(
          weekday: day.weekday,
          items: day.items
              .whereNot((item) => item.source?.kind == RuleSource.cohort)
              .toList(),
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

  /// Where his full rule comes from, who set it, and how many items are
  /// added on top («من قانون فصل رابعة، و٣ بنود زيادة»). [known] are the
  /// cohorts the app holds, which say whether a cohort is a class or a
  /// service. Commas part them: a «·» next to the count reads as «٠».
  String summaryInWords({Iterable<CoreCohort> known = const []}) => [
    fullRuleSource?.inWords(known: known) ?? source.label,
    ?_addedItemsInWords,
  ].join('، ');
}
