import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_edits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:equatable/equatable.dart';

/// What a servant has changed in a member's rule.
class MemberRuleChanges extends Equatable {
  final RuleEdits edits;

  /// A first day after today; none is today.
  final CairoDay? startsOn;

  /// [startsOn] as last saved.
  final CairoDay? savedStartsOn;

  @override
  List<Object?> get props => [edits, startsOn, savedStartsOn];

  const MemberRuleChanges({
    this.edits = const RuleEdits(),
    this.startsOn,
    this.savedStartsOn,
  });

  MemberRuleChanges withEdit(
    RuleItemEdit edit, {
    required RuleWeek savedWeek,
  }) => MemberRuleChanges(
    edits: edits.withEdit(edit, savedWeek: savedWeek),
    startsOn: startsOn,
    savedStartsOn: savedStartsOn,
  );

  MemberRuleChanges withItemAdded(
    RuleItem item, {
    required RuleWeek savedWeek,
  }) => MemberRuleChanges(
    edits: edits.withItemAdded(item, savedWeek: savedWeek),
    startsOn: startsOn,
    savedStartsOn: savedStartsOn,
  );

  MemberRuleChanges startingOn(CairoDay day, {required CairoDay today}) =>
      MemberRuleChanges(
        edits: edits,
        startsOn: day.daysSince(today) > 0 ? day : null,
        savedStartsOn: savedStartsOn,
      );

  /// The edits are in the rule now; the chosen first day stays.
  MemberRuleChanges afterSave() =>
      MemberRuleChanges(startsOn: startsOn, savedStartsOn: startsOn);

  CairoDay firstDayFrom(CairoDay today) => switch (startsOn) {
    final day? when day.daysSince(today) > 0 => day,
    _ => today,
  };
}
