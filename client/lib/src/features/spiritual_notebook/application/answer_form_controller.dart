import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';

class AnswerFormController extends AdvancedFormController {
  late final AdvancedTextFieldController<AnswerTextError> text;
  late final AdvancedFieldController<AnswerVerse?, AnswerTextError> verse;

  AnswerDraft get draft =>
      AnswerDraft(text: text.fieldValue, verse: verse.fieldValue);

  AnswerFormController(AnswerDraft initial)
    : super(
        debugName: 'answer',
        validationMode: ValidationMode.onUserInteraction,
      ) {
    text = AdvancedTextFieldController(
      initialValue: initial.text,
      validator: _errorOf,
    );
    verse = AdvancedFieldController(initialValue: initial.verse);
    registerFields([text, verse]);
  }

  void fillFrom(AnswerDraft draft) {
    text.prefill(draft.text);
    verse.prefill(draft.verse);
  }

  AnswerTextError? _errorOf(String typed) => switch (typed.coreLength) {
    0 => AnswerTextError.empty,
    > DayAnswer.maxTextLength => AnswerTextError.tooLong,
    _ => null,
  };
}
