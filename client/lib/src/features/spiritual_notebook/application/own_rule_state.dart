import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_edits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

sealed class OwnRuleState extends Equatable {
  const OwnRuleState();
}

final class OwnRuleLoading extends OwnRuleState {
  @override
  List<Object?> get props => [];

  const OwnRuleLoading();
}

/// The feature is off for him or he serves nowhere.
final class OwnRuleHidden extends OwnRuleState {
  @override
  List<Object?> get props => [];

  const OwnRuleHidden();
}

final class OwnRuleLoadFailed extends OwnRuleState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const OwnRuleLoadFailed(this.error);
}

/// The items he added, and what he has changed in them.
class OwnRuleEditing extends OwnRuleState {
  static const int maxItemsPerDay = 20;

  final OwnItems saved;

  final List<RuleWeekday> ruleWeekdays;

  final RuleEdits edits;

  /// What was last sent with no answer that settles it: the Core may hold it.
  final RuleWeek? unsettled;

  RuleWeek get savedWeek => RuleWeek.of(saved.weekdays);

  RuleWeek get draft => edits.applyTo(savedWeek);

  bool get hasUnsavedChanges => unsettled != null || draft != savedWeek;

  bool get canSave => overfullDay == null && hasUnsavedChanges;

  List<RuleEntry> get entries =>
      draft.entriesAsDraftOf(savedWeek, offered: const []);

  List<RuleItem> get programItemsToAdd => [
    for (final item in saved.offeredItems)
      if (draft.itemWith(item.key) == null &&
          heldDaysOf(item.key).length < DateTime.daysPerWeek)
        item,
  ];

  /// The first day with more items than the Core takes.
  CoreWeekday? get overfullDay => switch (draft.weekdays.firstWhereOrNull(
    (day) => day.items.length > maxItemsPerDay,
  )) {
    final day? => CoreWeekday.tryParse(day.weekday),
    null => null,
  };

  @override
  List<Object?> get props => [
    saved,
    ruleWeekdays,
    edits,
    unsettled,
  ];

  const OwnRuleEditing({
    required this.saved,
    required this.ruleWeekdays,
    this.edits = const RuleEdits(),
    this.unsettled,
  });

  OwnRuleEditing.from(OwnRuleEditing state)
    : this(
        saved: state.saved,
        ruleWeekdays: state.ruleWeekdays,
        edits: state.edits,
        unsettled: state.unsettled,
      );

  /// The days his rule has [key] on, other than as an item of his own.
  Set<CoreWeekday> heldDaysOf(String key) => {
    for (final day in ruleWeekdays)
      if (day.items.any(
        (item) => item.key == key && !item.isOwn,
      ))
        ?CoreWeekday.tryParse(day.weekday),
  };

  OwnRuleEditing withEdits(RuleEdits edits) => OwnRuleEditing(
    saved: saved,
    ruleWeekdays: ruleWeekdays,
    edits: edits,
    unsettled: unsettled,
  );

  /// His edits, put on what the Core has now.
  OwnRuleEditing readAs(OwnItems own, {RuleWeek? unsettled}) => OwnRuleEditing(
    saved: own,
    ruleWeekdays: ruleWeekdays,
    edits: edits,
    unsettled: unsettled,
  );
}

/// A save is on its way: every change waits for it.
final class OwnRuleSaving extends OwnRuleEditing {
  OwnRuleSaving.from(super.state) : super.from();
}

final class OwnRuleSaved extends OwnRuleEditing {
  /// The names of the items his rule has taken since, left out of the save on
  /// the days it has them.
  final List<String> leftOut;

  @override
  List<Object?> get props => [...super.props, leftOut];

  OwnRuleSaved.from(super.state, {required this.leftOut}) : super.from();
}

/// The last save did not end as saved, and his edits are kept.
sealed class OwnRuleNotSaved extends OwnRuleEditing {
  @override
  bool get canSave => overfullDay == null;

  OwnRuleNotSaved.from(super.state) : super.from();
}

final class OwnRuleSaveFailed extends OwnRuleNotSaved {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  OwnRuleSaveFailed.from(super.state, {required this.error}) : super.from();
}

/// What is checked before a save could not be read, so nothing was sent.
final class OwnRuleNotChecked extends OwnRuleNotSaved {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  OwnRuleNotChecked.from(super.state, {required this.error}) : super.from();
}

/// His items changed somewhere else, and his edits are now on what is there.
final class OwnRuleChangedElsewhere extends OwnRuleNotSaved {
  OwnRuleChangedElsewhere.from(super.state) : super.from();
}

/// The Core answered with items that are not the ones sent.
final class OwnRuleSaveUnconfirmed extends OwnRuleNotSaved {
  OwnRuleSaveUnconfirmed.from(super.state) : super.from();
}

/// Items of his own are no longer offered to him, so nothing was sent.
final class OwnRuleSaveWithdrawn extends OwnRuleNotSaved {
  OwnRuleSaveWithdrawn.from(super.state) : super.from();
}
