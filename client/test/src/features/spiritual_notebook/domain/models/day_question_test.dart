import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const question = <String, dynamic>{
    'key': 'q_0a1b2c3d',
    'type': 'check',
    'target': 1,
    'core': false,
    'title': 'موقف حسّيت فيه بربنا؟',
    'question': {
      'text': 'موقف حسّيت فيه بربنا؟',
      'answer_kind': 'text',
      'visibility': 'shared',
      'counts_in_points': true,
    },
  };

  DayItem itemWith({Object? answer, int value = 0}) =>
      DayItem.fromJson({...question, 'value': value, 'answer': answer});

  group('A question of a day', () {
    test('is not among the items to tick', () {
      final day = DayView.fromJson(const {
        'day': '2026-12-22',
        'editable': true,
        'items': [
          question,
          {'key': 'fasting', 'type': 'check', 'target': 1},
        ],
      });

      expect([for (final item in day.checkItems) item.key], ['fasting']);
      expect(
        [for (final item in day.questionItems) item.key],
        ['q_0a1b2c3d'],
      );
    });

    test('shows the question and who reads it before he answers', () {
      final item = itemWith();

      expect(item.seenQuestion, 'موقف حسّيت فيه بربنا؟');
      expect(item.seenVisibility, AnswerVisibility.shared);
    });

    for (final MapEntry(key: unknown, value: json) in const {
      'an answer of a visibility unknown here': <String, dynamic>{
        'key': 'q_0a1b2c3d',
        'question': {'text': 'سؤال', 'visibility': 'shared'},
        'answer': {'text': 'شكرته', 'visibility': 'friends'},
      },
      'a question with no visibility': <String, dynamic>{
        'key': 'q_0a1b2c3d',
        'question': {'text': 'سؤال'},
      },
      'a question the day does not carry': <String, dynamic>{
        'key': 'q_0a1b2c3d',
      },
    }.entries) {
      test('$unknown is read by its writer alone', () {
        expect(
          DayItem.fromJson(json).seenVisibility,
          AnswerVisibility.private,
        );
      });
    }

    test('once answered keeps the words and the reader of the answer', () {
      final item = itemWith(
        answer: const {
          'text': 'شكرته',
          'verse': null,
          'visibility': 'private',
          'question_text': 'السؤال القديم؟',
        },
        value: 1,
      );

      expect(item.seenQuestion, 'السؤال القديم؟');
      expect(item.seenVisibility, AnswerVisibility.private);
    });

    test('answered with no question kept shows the one asked now', () {
      final item = itemWith(
        answer: const {'text': 'شكرته', 'visibility': 'shared'},
        value: 1,
      );

      expect(item.seenQuestion, 'موقف حسّيت فيه بربنا؟');
    });

    test('with no answer and no mark is not answered', () {
      expect(itemWith().answerState, const Unanswered());
    });

    test('with its answer can be read', () {
      final item = itemWith(
        answer: const {'text': 'شكرته', 'visibility': 'private'},
        value: 1,
      );

      expect(item.answerState, isA<Answered>());
    });

    test('marked with no answer is answered and not shown', () {
      expect(itemWith(value: 1).answerState, const AnswerWithheld());
    });

    test('keeps the verse of its answer', () {
      final item = itemWith(
        answer: const {
          'text': 'طمنتني',
          'visibility': 'shared',
          'verse': {
            'book': 'JHN',
            'book_name': 'إنجيل يوحنا',
            'chapter': 3,
            'verse': 16,
          },
        },
      );

      expect(item.answer?.verse?.inWords, 'إنجيل يوحنا ٣: ١٦');
    });

    test("never prints the answer's words", () {
      final item = itemWith(
        answer: const {'text': 'سر بيني وبين ربنا', 'visibility': 'private'},
      );

      expect('$item ${item.answer}', isNot(contains('سر بيني وبين ربنا')));
    });
  });
}
