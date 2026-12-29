import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/standing_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/standing_questions_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/standing_questions_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_notes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/standing_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/written_question_card.dart';
import 'package:material_ui/material_ui.dart';

/// The standing questions once the Core's catalogue is read.
class StandingQuestionsView extends StatelessWidget {
  final List<StandingQuestion> questions;
  final StandingQuestionsState state;
  final StandingQuestionsCubit cubit;

  /// Why each question a class or service put there is not switched here.
  final Map<String, String> lockedInWords;

  final OldAnswersNotes oldAnswers;

  /// Holds each card's key, so that the screen can bring one into view.
  final Map<String, GlobalKey> cards;

  final VoidCallback onWrite;

  const StandingQuestionsView({
    required this.questions,
    required this.state,
    required this.cubit,
    required this.lockedInWords,
    required this.oldAnswers,
    required this.cards,
    required this.onWrite,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAnswers;
    final isEmpty = questions.isEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            key: isEmpty ? StandingQuestionsScreenKeys.noneOffered : null,
            isEmpty ? texts.question.noneReady : texts.question.readyHint,
          ),
          for (final question in questions)
            KeyedSubtree(
              key: cards.putIfAbsent(question.key, GlobalKey.new),
              child: StandingQuestionCard(
                key: StandingQuestionCardKeys.selfFor(question.key),
                question: question,
                held: state.week.itemWith(question.key),
                lockedInWords: lockedInWords[question.key],
                note: switch (state.week
                    .itemWith(question.key)
                    ?.onFirstDay
                    .question) {
                  final asked? => oldAnswers.of(question.key)?.on(asked),
                  null => null,
                },
                isWithoutDays: state.withoutDays.contains(question.key),
                onSwitched: (isOn) =>
                    isOn ? cubit.switchOn(question) : cubit.switchOff(question),
                onDaysChosen: (days) => cubit.chooseDays(question, days),
                onQuestionChanged: (asked) =>
                    cubit.changeQuestion(question, asked),
              ),
            ),
          for (final (index, item) in state.written.indexed)
            WrittenQuestionCard(
              question: item.question,
              index: index,
              onRemove: () => cubit.removeWritten(item),
            ),
          OutlinedButton(
            key: StandingQuestionsScreenKeys.writeOwn,
            style: OutlinedButton.styleFrom(
              foregroundColor: ColorScheme.of(context).onSurface,
            ),
            onPressed: onWrite,
            child: Text(texts.question.writeYourOwn),
          ),
        ],
      ),
    );
  }
}
