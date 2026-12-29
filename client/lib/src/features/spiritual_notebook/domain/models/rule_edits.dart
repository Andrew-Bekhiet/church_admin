import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:equatable/equatable.dart';

/// A servant's changes to a rule, one for each item in the order first made.
/// They are no copy of a week, so they can be shown on whichever rule the
/// chosen first day finds.
class RuleEdits extends Equatable {
  final Map<String, RuleItemEdit> _byKey;

  Iterable<RuleItem> get items => _byKey.values.map((edit) => edit.item);

  @override
  List<Object?> get props => [_byKey];

  const RuleEdits() : _byKey = const {};

  const RuleEdits._(this._byKey);

  RuleWeek applyTo(RuleWeek week) => _byKey.values.fold(
    week,
    (draft, edit) => draft.withEdit(edit),
  );

  /// With [edit] merged into what was already done to its item. An edit that
  /// leaves [savedWeek] as it is, is forgotten.
  RuleEdits withEdit(
    RuleItemEdit edit, {
    required RuleWeek savedWeek,
  }) {
    final before = _byKey[edit.item.key];
    final item = before?.item ?? edit.item;
    // What an edit leaves out keeps what was chosen before it.
    final merged = switch ((before, edit)) {
      (
        SetRuleItem(days: final daysBefore, target: final targetBefore),
        SetRuleItem(:final days, :final target),
      ) =>
        SetRuleItem(item, days ?? daysBefore, target: target ?? targetBefore),
      // New days keep the question asked before them.
      (
        SetRuleQuestion(:final question, days: final daysBefore),
        SetRuleItem(:final days),
      ) =>
        SetRuleQuestion(item, question, days ?? daysBefore),
      (
        SetRuleVerses(:final verses, days: final daysBefore),
        SetRuleItem(:final days),
      )
          when days == null || days.isNotEmpty =>
        SetRuleVerses(item, verses, days: days ?? daysBefore),
      _ => edit.withItem(item),
    };
    if (savedWeek.withEdit(merged) == savedWeek) {
      return RuleEdits._({..._byKey}..remove(item.key));
    }

    return RuleEdits._({..._byKey, item.key: merged});
  }

  /// [item] on the days [savedWeek] has it, else on every day.
  RuleEdits withItemAdded(RuleItem item, {required RuleWeek savedWeek}) =>
      withEdit(
        SetRuleItem(
          item,
          savedWeek.itemWith(item.key)?.days ?? WeekdaySet.everyDay.days,
        ),
        savedWeek: savedWeek,
      );
}
