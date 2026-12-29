import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_text.dart';

/// A question being written, or one of the rule being edited.
class QuestionFormController extends AdvancedFormController {
  /// The question of the rule; none for a new one.
  final RuleEntry? editing;

  late final AdvancedTextFieldController<QuestionError> text =
      AdvancedTextFieldController(
        initialValue: _before?.text ?? '',
        validator: _validateText,
      );

  late final AdvancedFieldController<AnswerKind, QuestionError> kind =
      AdvancedFieldController(
        initialValue: _before?.answerKind ?? AnswerKind.text,
      );

  late final AdvancedFieldController<AnswerVisibility, QuestionError>
  visibility = AdvancedFieldController(
    initialValue: _before?.visibility ?? AnswerVisibility.private,
  );

  late final AdvancedBooleanFieldController<QuestionError> countsInPoints =
      AdvancedBooleanFieldController(
        initialValue: _before?.countsInPoints ?? false,
      );

  late final AdvancedMultiSelectFieldController<CoreWeekday, QuestionError>
  days = AdvancedMultiSelectFieldController(
    initialValue: editing?.lastHeld?.days ?? WeekdaySet.everyDay.days,
    options: [...WeekdaySet.everyDay.days],
    validator: (days) => days.isEmpty ? QuestionError.noDay : null,
  );

  RuleQuestion? get _before => editing?.item.question;

  /// A standing question's words and kind are the Core's.
  bool get isStanding => editing?.item.isStandingQuestion ?? false;

  /// The question as filled in.
  RuleQuestion get question => RuleQuestion(
    text: text.fieldValue.asCoreKeeps,
    answerKind: kind.fieldValue,
    visibility: visibility.fieldValue,
    countsInPoints: countsInPoints.fieldValue,
  );

  QuestionFormController({this.editing}) : super(debugName: 'question') {
    registerFields([text, kind, visibility, countsInPoints, days]);
  }

  /// The question and its days as filled in, or null when a field is wrong.
  Future<NewQuestionItem?> validatedQuestion() async {
    if (!await validate()) return null;

    return NewQuestionItem(question, days: days.fieldValue);
  }

  QuestionError? _validateText(String typed) => switch (typed) {
    _ when isStanding || RuleQuestion.takesText(typed) => null,
    _ when typed.coreLength == 0 => QuestionError.noText,
    _ => QuestionError.textTooLong,
  };
}
