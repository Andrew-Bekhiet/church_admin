import 'package:church_admin/church_admin.dart';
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
