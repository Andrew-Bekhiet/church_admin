import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/question_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_text.dart';
import 'package:material_ui/material_ui.dart';

class QuestionTextField extends StatelessWidget {
  final AdvancedTextFieldController<QuestionError> field;

  const QuestionTextField(this.field, {super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return AdvancedFieldBuilder<String, QuestionError>(
      field: field,
      builder: (_, state, _) => AdvancedTextInput(
        key: QuestionSheetKeys.text,
        field: field,
        labelText: texts.notebookAnswers.question.title,
        maxLines: null,
        textInputAction: TextInputAction.newline,
        // Counted as the Core counts, which `maxLength` does not.
        counterText: texts.notebook.valueOfGoal(
          value: state.value.coreLength,
          goal: RuleQuestion.maxTextLength,
        ),
        translateError: (error) => error.messageIn(texts),
        errorKey: QuestionSheetKeys.textError,
      ),
    );
  }
}
