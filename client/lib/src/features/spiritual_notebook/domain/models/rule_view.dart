import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class RuleView extends Equatable {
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
}
