import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// What says which answers already written stay as they were, for each
/// question of a rule.
class OldAnswersNotes extends Equatable {
  final RuleWeek weekBeforeChange;
  final CairoDay from;
  final CairoDay today;

  @override
  List<Object?> get props => [weekBeforeChange, from, today];

  const OldAnswersNotes({
    required this.weekBeforeChange,
    required this.from,
    required this.today,
  });

  /// None for a question that was not asked before the change.
  OldAnswersNote? of(String key) =>
      switch (weekBeforeChange.itemWith(key)?.onFirstDay.question) {
        final before? => OldAnswersNote(
          before: before,
          from: from,
          today: today,
        ),
        null => null,
      };
}
