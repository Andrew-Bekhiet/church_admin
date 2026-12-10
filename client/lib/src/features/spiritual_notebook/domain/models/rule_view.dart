import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class RuleView extends Equatable {
  static const String _locale = 'ar_EG';

  final RuleSource source;
  final String setByKind;
  final String? setByName;
  final String? effectiveDate;
  final List<RuleWeekday> weekdays;
  final List<RuleItem> offeredItems;
  final RuleView? upcoming;

  /// Where the person's full rule comes from: the program, his own or a
  /// class's or service's `replace` rule. None from a Core that does not say.
  final ItemSource? fullRuleSource;

  /// The classes' and services' rules that reach the person.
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

  @override
  List<Object?> get props => [
    source,
    setByKind,
    setByName,
    effectiveDate,
    weekdays,
    offeredItems,
    upcoming,
    fullRuleSource,
    groupRules,
  ];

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

  factory RuleView.fromJson(Map<String, dynamic> json) {
    final rawSetBy = json['set_by'];
    final rawWeekdays = json['weekdays'];
    final rawOffered = json['offered_items'];
    final rawUpcoming = json['upcoming'];
    final rawFullRuleSource = json['full_rule_source'];
    final rawGroupRules = json['group_rules'];

    return RuleView(
      source: RuleSource.fromWire(json['source']?.toString()),
      setByKind: rawSetBy is Map<String, dynamic>
          ? rawSetBy['kind']?.toString() ?? 'program'
          : 'program',
      setByName: rawSetBy is Map<String, dynamic>
          ? rawSetBy['name']?.toString()
          : null,
      effectiveDate: json['effective_date']?.toString(),
      weekdays: rawWeekdays is List
          ? rawWeekdays
                .whereType<Map<String, dynamic>>()
                .map(RuleWeekday.fromJson)
                .toList()
          : const [],
      offeredItems: rawOffered is List
          ? rawOffered
                .whereType<Map<String, dynamic>>()
                .map(RuleItem.fromJson)
                .toList()
          : const [],
      upcoming: rawUpcoming is Map<String, dynamic>
          ? RuleView.fromJson(rawUpcoming)
          : null,
      fullRuleSource: rawFullRuleSource is Map<String, dynamic>
          ? ItemSource.fromJson(rawFullRuleSource)
          : null,
      groupRules: rawGroupRules is List
          ? rawGroupRules
                .whereType<Map<String, dynamic>>()
                .map(ReachingGroupRule.fromJson)
                .toList()
          : const [],
    );
  }

  /// Where his full rule comes from, who set it, and how many items are
  /// added on top («من قانون فصل رابعة، و٣ بنود زيادة»). [known] are the
  /// cohorts the app holds, which say whether a cohort is a class or a
  /// service. Commas part them: a «·» next to the count reads as «٠».
  String summaryInWords({Iterable<CoreCohort> known = const []}) => [
    fullRuleSource?.inWords(known: known) ?? source.label,
    ?_addedItemsInWords,
  ].join('، ');
}
