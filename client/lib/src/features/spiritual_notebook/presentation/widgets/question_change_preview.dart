import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_note.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/day_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// What the change does to the old answers, and how it will look.
class QuestionChangePreview extends StatelessWidget {
  final RuleQuestion question;
  final OldAnswersNote? oldAnswers;
  final bool isOwn;

  const QuestionChangePreview({
    required this.question,
    this.isOwn = false,
    this.oldAnswers,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAnswers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (oldAnswers?.on(question) case final note?)
          Text(
            note,
            key: QuestionSheetKeys.oldAnswers,
            style: TextTheme.of(context).bodyMedium?.copyWith(
              color: ColorScheme.of(context).onSurfaceVariant,
            ),
          ),
        if (question.text.isNotEmpty) ...[
          Text(
            isOwn ? texts.question.previewOwn : texts.question.previewMember,
            style: TextTheme.of(context).titleSmall,
          ),
          DayQuestionCard(
            key: QuestionSheetKeys.preview,
            question: question.text,
            visibility: question.visibility,
          ),
        ],
      ],
    );
  }
}
