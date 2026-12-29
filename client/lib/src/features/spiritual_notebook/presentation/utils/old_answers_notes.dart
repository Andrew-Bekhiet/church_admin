import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_note.dart';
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
