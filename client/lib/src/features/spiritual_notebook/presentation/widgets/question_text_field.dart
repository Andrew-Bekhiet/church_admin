import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class QuestionTextField extends StatelessWidget {
  final AdvancedTextFieldController<QuestionError> field;

  const QuestionTextField(this.field, {super.key});

  @override
  Widget build(BuildContext context) =>
      AdvancedFieldBuilder<String, QuestionError>(
        field: field,
        builder: (context, state, _) => AdvancedTextInput(
          key: QuestionSheetKeys.text,
          field: field,
          labelText: 'السؤال',
          maxLines: null,
          textInputAction: TextInputAction.newline,
          // Counted as the Core counts, which `maxLength` does not.
          counterText:
              '${state.value.coreLength.inArabicDigits} من '
              '${RuleQuestion.maxTextLength.inArabicDigits}',
          translateError: (error) => error.message,
          errorKey: QuestionSheetKeys.textError,
        ),
      );
}
