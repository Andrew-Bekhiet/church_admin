import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';

enum QuestionError {
  noText,
  textTooLong,
  noDay;

  String get message => switch (this) {
    noText => 'اكتب السؤال',
    textTooLong =>
      'السؤال أطول من ${RuleQuestion.maxTextLength.inArabicDigits} حرف',
    noDay => 'اختار يوم واحد على الأقل',
  };
}
