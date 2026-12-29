import 'package:church_admin/src/features/spiritual_notebook/application/standing_questions_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_question.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The standing questions of one rule being written.
class StandingQuestionsCubit extends Cubit<StandingQuestionsState> {
  StandingQuestionsCubit({required RuleWeek saved, required RuleWeek week})
    : super(StandingQuestionsState(saved: saved, opened: week, week: week));

  void switchOn(StandingQuestion question) => emit(state.switchedOn(question));

  void switchOff(StandingQuestion question) =>
      emit(state.switchedOff(question));

  void chooseDays(StandingQuestion question, Set<CoreWeekday> days) =>
      emit(state.withDays(question, days));

  void changeQuestion(StandingQuestion question, RuleQuestion asked) =>
      emit(state.withQuestion(question, asked));

  void addWritten(NewQuestionItem item) => emit(state.withWritten(item));

  void removeWritten(NewQuestionItem item) => emit(state.withoutWritten(item));
}
