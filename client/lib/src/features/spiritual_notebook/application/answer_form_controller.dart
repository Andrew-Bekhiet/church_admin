import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_text_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_text.dart';

class AnswerFormController extends AdvancedFormController {
  final AnswerDraft _initial;
  late final text = AdvancedTextFieldController<AnswerTextError>(
    initialValue: _initial.text,
    validator: _errorOf,
  );
  late final verse = AdvancedFieldController<AnswerVerse?, AnswerTextError>(
    initialValue: _initial.verse,
  );

  AnswerDraft get draft =>
      AnswerDraft(text: text.fieldValue, verse: verse.fieldValue);

  AnswerFormController(this._initial)
    : super(
        debugName: 'answer',
        validationMode: ValidationMode.onUserInteraction,
      ) {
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
