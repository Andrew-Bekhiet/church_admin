import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:equatable/equatable.dart';

sealed class DayAnswerState extends Equatable {
  @override
  List<Object?> get props => const [];

  const DayAnswerState();
}

final class Unanswered extends DayAnswerState {
  const Unanswered();
}

final class Answered extends DayAnswerState {
  final DayAnswer answer;

  @override
  List<Object?> get props => [answer];

  const Answered(this.answer);
}

/// Answered, and the words are not shown to this reader.
final class AnswerWithheld extends DayAnswerState {
  const AnswerWithheld();
}
