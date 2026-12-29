import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_counts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_questions_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_question.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  const answerPath =
      '/v1/profiles/profile-1/days/2026-12-22/answers/q_00000001';
  const emptyDay = FakeCoreReply(200, {'day': '2026-12-22', 'items': []});
  const catalogReply = FakeCoreReply(200, {
    'items': [
      {
        'key': 'q_00000001',
        'text': 'إيه أكتر آية أثّرت فيك النهارده؟',
        'answer_kind': 'verse_text',
      },
    ],
    'suggestions': ['حاجة تشكر ربنا عليها'],
  });

  late FakeCoreServer server;
  late CoreQuestionsApi api;

  setUp(() {
    server = FakeCoreServer();
    api = CoreQuestionsApi(http: server.httpClient);
  });

  group('CoreQuestionsApi', () {
    test('an answer goes with what he saw and the words as kept', () async {
      server.reply(answerPath, [emptyDay]);

      await api.writeAnswer(
        profileId: 'profile-1',
        day: '2026-12-22',
        itemKey: 'q_00000001',
        opId: 'op-1',
        draft: const AnswerDraft(
          text: ' طمنتني\r\nجدًا ',
          verse: AnswerVerse(
            book: 'JHN',
            bookName: 'إنجيل يوحنا',
            chapter: 3,
            verse: 16,
          ),
        ),
        seen: const SeenQuestion(
          text: 'السؤال القديم؟',
          visibility: AnswerVisibility.shared,
        ),
      );

      final request = server.requestsTo(answerPath).single;
      expect(request.method, 'PUT');
      expect(request.data, {
        'op_id': 'op-1',
        'text': 'طمنتني\nجدًا',
        'verse': {'book': 'JHN', 'chapter': 3, 'verse': 16},
        'seen_visibility': 'shared',
        'seen_question': 'السؤال القديم؟',
      });
    });

    test('the standing questions are asked of the Core once', () async {
      server.reply('/v1/rule-questions', [catalogReply]);

      await api.getRuleQuestions();
      final catalog = await api.getRuleQuestions();

      expect(server.requestsTo('/v1/rule-questions'), hasLength(1));
      expect(
        catalog,
        const RuleQuestionsCatalog(
          standing: [
            StandingQuestion(
              key: 'q_00000001',
              text: 'إيه أكتر آية أثّرت فيك النهارده؟',
              answerKind: AnswerKind.verseText,
            ),
          ],
          suggestions: ['حاجة تشكر ربنا عليها'],
        ),
      );
    });

    test('an empty list of standing questions is asked for again', () async {
      server.reply('/v1/rule-questions', [
        const FakeCoreReply(200, {'items': [], 'suggestions': []}),
        catalogReply,
      ]);

      await api.getRuleQuestions();
      final catalog = await api.getRuleQuestions();

      expect(catalog.standing.single.key, 'q_00000001');
    });

    test('his answers are read page by page', () async {
      const path = '/v1/profiles/profile-1/answers';
      server.reply(path, [
        const FakeCoreReply(200, {'items': [], 'next_cursor': 'abc'}),
      ]);

      final page = await api.getOwnAnswers('profile-1', cursor: 'a+b&c=d');

      expect(page.nextCursor, 'abc');
      expect(
        server.requestsTo(path).single.uri.query,
        'limit=50&cursor=a%2Bb%26c%3Dd',
      );
    });

    test("a person's answers are asked for by his ref", () async {
      const path = '/v1/people/core:ab12/answers';
      server.reply(path, [
        const FakeCoreReply(200, {'items': [], 'next_cursor': null}),
      ]);

      final page = await api.getPersonAnswers('core:ab12');

      expect(page.nextCursor, isNull);
      expect(server.requestsTo(path).single.uri.queryParameters, {
        'limit': '50',
      });
    });

    test("a class's questions are read", () async {
      server.reply('/v1/cohorts/cohort-1/questions', [
        const FakeCoreReply(200, {
          'items': [
            {
              'key': 'q_00000002',
              'question': {
                'text': 'حاسس إن بابا يسوع عايز يقولك إيه؟',
                'answer_kind': 'text',
                'visibility': 'shared',
                'counts_in_points': true,
              },
              'weekdays': [0, 3],
              'rule_id': 'rule-1',
              'cohort_name': 'رابعة',
            },
          ],
        }),
      ]);

      final questions = await api.getCohortQuestions('cohort-1');

      expect(questions.single.weekdays, {
        CoreWeekday.sunday,
        CoreWeekday.wednesday,
      });
      expect(questions.single.question.visibility, AnswerVisibility.shared);
    });

    test("a class's answers are asked for by question and day", () async {
      const path = '/v1/cohorts/cohort-1/answers';
      server.reply(path, [
        const FakeCoreReply(200, {
          'day': '2026-12-22',
          'counts': {'answered': 2, 'shared': 1, 'not_yet': 5},
        }),
      ]);

      final answers = await api.getCohortAnswers(
        'cohort-1',
        itemKey: 'q_00000001',
        day: '2026-12-22',
      );

      expect(server.requestsTo(path).single.uri.queryParameters, {
        'item_key': 'q_00000001',
        'day': '2026-12-22',
      });
      expect(
        answers.counts,
        const AnswerCounts(answered: 2, shared: 1, notYet: 5),
      );
    });
  });
}
