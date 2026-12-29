import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_question_notes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 26);
  const tomorrow = CairoDay(year: 2026, month: 12, day: 27);
  const later = CairoDay(year: 2026, month: 12, day: 30);
  const shared = RuleQuestion(
    text: 'موقف حسّيت فيه بربنا؟',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.shared,
    countsInPoints: false,
  );
  const private = RuleQuestion(
    text: 'موقف حسّيت فيه بربنا؟',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.private,
    countsInPoints: false,
  );
  const reworded = RuleQuestion(
    text: 'إيه اللي فرّحك؟',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.shared,
    countsInPoints: false,
  );

  setUpAll(() => initializeDateFormatting('ar_EG'));

  String? note(RuleQuestion from, RuleQuestion to, CairoDay day) =>
      to.noteOnAnswersOf(from, from: day, today: today);

  test('nothing is said when the words and the reader stay', () {
    const counted = RuleQuestion(
      text: 'موقف حسّيت فيه بربنا؟',
      answerKind: AnswerKind.verseText,
      visibility: AnswerVisibility.shared,
      countsInPoints: true,
    );

    expect(note(shared, counted, tomorrow), isNull);
  });

  test('made private: what reached him still does, from tomorrow not', () {
    expect(
      note(shared, private, tomorrow),
      'الإجابات اللي اتكتبت وهي «بتوصل» هتفضل توصلك. '
      'ومن بكرة الإجابات الجديدة هتبقى خاصة.',
    );
  });

  test('made shared: what was private stays so, from today not', () {
    expect(
      note(private, shared, today),
      'الإجابات اللي اتكتبت وهي «خاصة» هتفضل خاصة. '
      'ومن النهارده الإجابات الجديدة هتوصلك.',
    );
  });

  test('reworded: the answers stay under the old words', () {
    expect(
      note(shared, reworded, later),
      'الإجابات اللي اتكتبت هتفضل على السؤال القديم.',
    );
  });

  test('reworded and made private from a later day says both', () {
    expect(
      note(reworded, private, later),
      'الإجابات اللي اتكتبت وهي «بتوصل» هتفضل توصلك. '
      'ومن ${later.dayAndMonth} الإجابات الجديدة هتبقى خاصة. '
      'الإجابات اللي اتكتبت هتفضل على السؤال القديم.',
    );
  });
}
