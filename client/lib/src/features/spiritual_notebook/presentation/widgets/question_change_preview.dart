import 'package:church_admin/church_admin.dart';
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
  Widget build(BuildContext context) => Column(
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
          isOwn ? 'هيظهر لك كده' : 'هيظهر للمخدوم كده',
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
