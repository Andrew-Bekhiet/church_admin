import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_answers.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_answers_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_questions_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const followed = <String, dynamic>{
    'person_ref': 'core:ab12',
    'display_name': 'مينا سمير',
    'day': '2026-12-22',
    'item_key': 'q_00000001',
    'question_text': 'إيه أكتر آية أثّرت فيك النهارده؟',
    'answered': true,
    'shared': true,
    'text': 'طمنتني',
    'verse': {
      'book': 'JHN',
      'book_name': 'إنجيل يوحنا',
      'chapter': 3,
      'verse': 16,
    },
  };

  group('Answers as the Core sends them', () {
    test('keep a shared one whole', () {
      final answer = FollowedAnswer.fromJson(followed);

      expect(
        (answer.personRef, answer.isShared, answer.text, answer.verse?.verse),
        ('core:ab12', true, 'طمنتني', 16),
      );
    });

    test('keep a private one with no words', () {
      final answer = FollowedAnswer.fromJson(const {
        'person_ref': '5513',
        'display_name': null,
        'shared': false,
        'text': null,
        'verse': null,
      });

      expect(
        (answer.isShared, answer.text, answer.verse, answer.displayName),
        (false, null, null, null),
      );
    });

    test('read his own with a visibility unknown here as private', () {
      final page = OwnAnswersPage.fromJson(const {
        'items': [
          {'day': '2026-12-22', 'visibility': 'friends', 'verse': null},
        ],
        'next_cursor': null,
      });

      expect(page.items.single.visibility, AnswerVisibility.private);
    });

    test('read with nothing in them as empty', () {
      expect(OwnAnswersPage.fromJson(const {}).items, isEmpty);
      expect(PersonAnswersPage.fromJson(const {}).items, isEmpty);
      expect(CohortAnswers.fromJson(const {}).counts.answered, 0);
      expect(CohortQuestion.fromJson(const {}).weekdays, isEmpty);
      expect(RuleQuestionsCatalog.fromJson(const {}).suggestions, isEmpty);
      expect(OwnItems.fromJson(const {}).isAvailable, isFalse);
    });

    test('never print words or names', () {
      final followedPage = PersonAnswersPage.fromJson(const {
        'items': [followed],
      });
      final ownPage = OwnAnswersPage.fromJson(const {
        'items': [followed],
      });

      final printed =
          '$followedPage ${followedPage.items} $ownPage ${ownPage.items}';

      expect(printed, isNot(contains('طمنتني')));
      expect(printed, isNot(contains('مينا')));
      expect(printed, isNot(contains('أثّرت')));
    });
  });

  group('A standing question turned on', () {
    test('starts private and out of the points', () {
      const standing = StandingQuestion(
        key: 'q_00000002',
        text: 'حاسس إن بابا يسوع عايز يقولك إيه؟',
        answerKind: AnswerKind.text,
      );

      expect(standing.item.toWriteJson(), {
        'key': 'q_00000002',
        'target': 1,
        'question': {'visibility': 'private', 'counts_in_points': false},
      });
    });
  });
}
