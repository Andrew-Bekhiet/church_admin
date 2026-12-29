import 'package:church_admin/src/features/spiritual_notebook/application/own_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const john = AnswerVerse(
    book: 'JHN',
    bookName: 'إنجيل يوحنا',
    chapter: 3,
    verse: 16,
  );

  OwnAnswer answer(
    String day,
    String key,
    String text, {
    String question = 'سؤال',
    AnswerVerse? verse,
  }) => OwnAnswer(
    day: day,
    itemKey: key,
    questionText: question,
    text: text,
    visibility: AnswerVisibility.private,
    verse: verse,
  );

  final verse = answer('2026-12-20', 'q_00000001', 'طَمْأَنَتْني', verse: john);
  final message = answer('2026-12-02', 'q_00000002', 'متخافش، أنا معاك');
  final old = answer(
    '2026-11-30',
    'q_0a1b2c3d',
    'صليت ٣ مرات',
    question: 'شكرته على إيه؟',
  );
  final all = OwnAnswersLoaded(answers: [verse, message, old]);
  const december = CairoDay(year: 2026, month: 12, day: 1);
  const november = CairoDay(year: 2026, month: 11, day: 1);

  List<OwnAnswer> found(String query) =>
      all.copyWith(query: query).shownByMonth.values.expand((e) => e).toList();

  group("a servant's loaded answers", () {
    test('are grouped by month, newest first', () {
      expect(all.shownByMonth, {
        december: [verse, message],
        november: [old],
      });
      expect(all.shownByMonth.keys.toList(), [december, november]);
    });

    test('keep an answer whose day cannot be read, under no month', () {
      final unreadable = answer('??', 'q_0a1b2c3d', 'يوم غريب');

      expect(OwnAnswersLoaded(answers: [unreadable]).shownByMonth, {
        null: [unreadable],
      });
    });

    test('under «آياتي» are those with a verse', () {
      expect(
        all
            .copyWith(filter: OwnAnswersFilter.verses)
            .shownByMonth
            .values
            .single,
        [verse],
      );
      expect(all.versesCount, 1);
    });

    test('under «رسايل ربنا ليّا» are the answers to that question', () {
      expect(
        all
            .copyWith(filter: OwnAnswersFilter.messages)
            .shownByMonth
            .values
            .single,
        [message],
      );
    });

    test('are found by what he wrote, without its vowel marks', () {
      expect(found('  طمأنتني '), [verse]);
    });

    test('are found by the question as it was', () {
      expect(found('شكرته'), [old]);
    });

    test('are found by the book and numbers of a verse, in Latin digits', () {
      expect(found('يوحنا 3:16'), [verse]);
      expect(found('يوحنا ٣:١٦'), [verse]);
    });

    test('are found whichever hamza or digits are typed', () {
      expect(found('انا'), [message]);
      expect(found('صليت ۳'), [old]);
    });

    test('are none when nothing holds the words', () {
      expect(found('زكا'), isEmpty);
    });

    test('never print what he wrote or searched', () {
      expect(
        all.copyWith(query: 'سر خاص').toString(),
        'OwnAnswersLoaded',
      );
    });
  });
}
