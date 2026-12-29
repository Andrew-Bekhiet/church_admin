import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_question_notes.dart';

class OldAnswersNote {
  /// The question in force before the change.
  final RuleQuestion before;
  final CairoDay from;
  final CairoDay today;

  const OldAnswersNote({
    required this.before,
    required this.from,
    required this.today,
  });

  String? on(RuleQuestion asked) =>
      asked.noteOnAnswersOf(before, from: from, today: today);
}
