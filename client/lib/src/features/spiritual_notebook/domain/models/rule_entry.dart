import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// One place on a rule screen: an item the rule [held], with its days, or one
/// it may take.
class RuleEntry extends Equatable {
  final RuleItem item;

  final GroupedRuleItem? held;

  bool get isInRule => held != null;

  bool get showsNumber => isInRule && !item.isCheck;

  RuleItemSection get section => item.section;

  @override
  List<Object?> get props => [item, held];

  const RuleEntry({required this.item, this.held});

  RuleEntry.held(GroupedRuleItem held) : this(item: held.first, held: held);

  /// Null is the whole week.
  bool isShownOn(int? weekday) =>
      weekday == null || (held?.itemByDay.containsKey(weekday) ?? false);

  RuleItem shownOn(int? weekday) => held?.itemByDay[weekday] ?? item;

  String numberInWords(int? weekday) => switch ((held, weekday)) {
    (final held?, null) => held.targetInWords,
    _ => shownOn(weekday).target.inArabicDigits,
  };

  /// Its days, which only the whole week says.
  String? daysInWords(int? weekday) =>
      weekday == null ? held?.daysInWords : null;

  /// None for an item the rule does not have.
  String? sourceInWords(
    int? weekday, {
    Iterable<CoreCohort> known = const [],
  }) => isInRule ? shownOn(weekday).source?.tagInWords(known: known) : null;

  /// The raise of [weekday], or the week's first.
  String? raisedInWords(
    int? weekday, {
    Iterable<CoreCohort> known = const [],
  }) {
    final shown = weekday == null ? held?.itemByDay.values : [shownOn(weekday)];

    return shown
        ?.firstWhereOrNull((item) => item.raisedBy != null)
        ?.raisedInWords(known: known);
  }
}
