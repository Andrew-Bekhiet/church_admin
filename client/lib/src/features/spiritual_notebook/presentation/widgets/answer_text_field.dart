import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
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
  Widget build(BuildContext context) =>
      AdvancedFieldBuilder<String, AnswerTextError>(
        field: field,
        builder: (context, text, _) => TextField(
          key: AnswerQuestionScreenKeys.text,
          controller: field.textController,
          focusNode: field.focusNode,
          readOnly: !isOpen,
          minLines: 6,
          maxLines: null,
          decoration: InputDecoration(
            labelText: 'إجابتك',
            alignLabelWithHint: true,
            // Counted as the Core counts, which `maxLength` does not.
            counterText:
                '${text.value.coreLength.inArabicDigits} من '
                '${DayAnswer.maxTextLength.inArabicDigits}',
            error: switch (text.error) {
              final error? => AnnouncedErrorText(
                switch (error) {
                  AnswerTextError.empty => 'اكتب إجابتك الأول',
                  AnswerTextError.tooLong => 'الإجابة أطول من اللازم، اختصرها',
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
