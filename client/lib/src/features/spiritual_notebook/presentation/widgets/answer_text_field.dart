import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_text_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/answer_question_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_text.dart';
import 'package:material_ui/material_ui.dart';

class AnswerTextField extends StatelessWidget {
  final AdvancedTextFieldController<AnswerTextError> field;
  final bool isOpen;

  /// Where the error is, to scroll to it.
  final Key errorAnchor;

  const AnswerTextField(
    this.field, {
    required this.isOpen,
    required this.errorAnchor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return AdvancedFieldBuilder<String, AnswerTextError>(
      field: field,
      builder: (_, text, _) => TextField(
        key: AnswerQuestionScreenKeys.text,
        controller: field.textController,
        focusNode: field.focusNode,
        readOnly: !isOpen,
        minLines: 6,
        maxLines: null,
        decoration: InputDecoration(
          labelText: texts.notebookAnswers.answer.title,
          alignLabelWithHint: true,
          // Counted as the Core counts, which `maxLength` does not.
          counterText: texts.notebook.valueOfGoal(
            value: text.value.coreLength,
            goal: DayAnswer.maxTextLength,
          ),
          error: switch (text.error) {
            final error? => AnnouncedErrorText(
              switch (error) {
                AnswerTextError.empty => texts.notebookAnswers.answer.empty,
                AnswerTextError.tooLong => texts.notebookAnswers.answer.tooLong,
              },
              key: errorAnchor,
              textKey: AnswerQuestionScreenKeys.textError,
            ),
            null => null,
          },
        ),
      ),
    );
  }
}
