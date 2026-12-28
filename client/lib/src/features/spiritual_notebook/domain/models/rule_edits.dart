import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// A servant's changes to a rule, one for each item in the order first made.
/// They are no copy of a week, so they can be shown on whichever rule the
/// chosen first day finds.
class RuleEdits extends Equatable {
  /// Each edit with the item it was made on.
  final Map<String, ({RuleItem item, RuleItemEdit edit})> _byKey;

  Iterable<RuleItem> get items => _byKey.values.map((change) => change.item);

  @override
  List<Object?> get props => [_byKey];

  const RuleEdits() : _byKey = const {};

  const RuleEdits._(this._byKey);

  RuleWeek applyTo(RuleWeek week) => _byKey.values.fold(
    week,
    (draft, change) => draft.withEdit(change.item, change.edit),
  );

  /// With [edit] of [item] merged into what was already done to it. An edit
  /// that leaves [saved] as it is, is forgotten.
  RuleEdits withEdit(
    RuleItem item,
    RuleItemEdit edit, {
    required RuleWeek saved,
  }) {
    final before = _byKey[item.key];
    // Days chosen with no target keep the target typed before them.
    final merged = switch ((before?.edit, edit)) {
      (
        SetRuleItemDays(:final target?),
        SetRuleItemDays(:final days, target: null),
      ) =>
        SetRuleItemDays(days, target: target),
      _ => edit,
    };
    final change = (item: before?.item ?? item, edit: merged);
    if (saved.withEdit(change.item, change.edit) == saved) {
      return RuleEdits._({..._byKey}..remove(item.key));
    }

    return RuleEdits._({..._byKey, item.key: change});
  }
}
