import 'package:church_admin/church_admin.dart';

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
