import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const john = AnswerVerse(
    book: 'JHN',
    bookName: 'إنجيل يوحنا',
    chapter: 3,
    verse: 16,
  );

  DayAnswer kept(String text, {AnswerVerse? verse}) => DayAnswer(
    text: text,
    visibility: AnswerVisibility.private,
    verse: verse,
  );

  group('An answer being written', () {
    test('is held by the day that has the same words and verse', () {
      const draft = AnswerDraft(text: 'طمنتني', verse: john);

      expect(draft.isHeldAs(kept('طمنتني', verse: john)), isTrue);
    });

    test('is held though typed with Windows line ends and spaces', () {
      const draft = AnswerDraft(text: '  شكرته\r\nوفرحت ');

      expect(draft.isHeldAs(kept('شكرته\nوفرحت')), isTrue);
    });

    test('is held though typed with a lone carriage return', () {
      const draft = AnswerDraft(text: 'شكرته\rوفرحت');

      expect(draft.isHeldAs(kept('شكرته\nوفرحت')), isTrue);
    });

    test('is not held by other words', () {
      const draft = AnswerDraft(text: 'شكرته');

      expect(draft.isHeldAs(kept('شكرته كتير')), isFalse);
    });

    test('is not held under another verse', () {
      const draft = AnswerDraft(text: 'طمنتني', verse: john);
      const other = AnswerVerse(
        book: 'JHN',
        bookName: 'إنجيل يوحنا',
        chapter: 3,
        verse: 17,
      );

      expect(draft.isHeldAs(kept('طمنتني', verse: other)), isFalse);
    });

    test('is not held once its verse is gone', () {
      const draft = AnswerDraft(text: 'طمنتني', verse: john);

      expect(draft.isHeldAs(kept('طمنتني')), isFalse);
    });

    test('is not held by a day with no answer', () {
      expect(const AnswerDraft(text: 'طمنتني').isHeldAs(null), isFalse);
    });

    test('takes a thousand emoji and no more', () {
      expect(AnswerDraft(text: '🙏' * 1000).isValid, isTrue);
      expect(AnswerDraft(text: '🙏' * 1001).isValid, isFalse);
    });

    test('counts an Arabic mark as a character of its own', () {
      expect(AnswerDraft(text: 'بَ' * 500).isValid, isTrue);
      expect(AnswerDraft(text: '${'بَ' * 500}ب').isValid, isFalse);
    });

    test('with spaces alone is not taken', () {
      expect(const AnswerDraft(text: ' \r\n ').isValid, isFalse);
    });

    test('never prints its words', () {
      const draft = AnswerDraft(text: 'سر بيني وبين ربنا');

      expect('$draft', isNot(contains('سر بيني وبين ربنا')));
    });
  });

  group('The words of a question', () {
    test('take two hundred emoji and no more', () {
      expect(RuleQuestion.takesText('🙏' * 200), isTrue);
      expect(RuleQuestion.takesText('🙏' * 201), isFalse);
    });

    test('are sent without the spaces around them, as they are counted', () {
      const question = RuleQuestion(
        text: ' فرّحك إيه؟\r\n',
        answerKind: AnswerKind.text,
        visibility: AnswerVisibility.private,
        countsInPoints: false,
      );

      expect(question.toWriteJson(isStanding: false)['text'], 'فرّحك إيه؟');
    });

    test('are counted without the spaces around them', () {
      expect(RuleQuestion.takesText(' ${'س' * 200} '), isTrue);
      expect(RuleQuestion.takesText('   '), isFalse);
    });
  });
}
