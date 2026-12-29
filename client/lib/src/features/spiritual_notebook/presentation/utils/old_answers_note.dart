import 'package:church_admin/church_admin.dart';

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
