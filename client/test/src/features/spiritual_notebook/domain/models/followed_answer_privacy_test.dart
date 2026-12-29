import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_answers_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const secret = 'سر بينه وبين ربنا';
  const json = <String, dynamic>{
    'day': '2026-12-22',
    'item_key': 'q_0a1b2c3d',
    'question_text': 'عملت إيه؟',
    'shared': false,
    'text': secret,
    'verse': {'book': 'JHN', 'book_name': 'يوحنا', 'chapter': 3, 'verse': 16},
  };

  group('An answer a follower is not given', () {
    test('keeps neither its words nor its verse', () {
      final answer = FollowedAnswer.fromJson(json);

      expect(answer.text, isNull);
      expect(answer.verse, isNull);
    });

    test('keeps neither when the Core does not say it is shared', () {
      final answer = FollowedAnswer.fromJson({...json}..remove('shared'));

      expect(answer.text, isNull);
      expect(answer.verse, isNull);
    });
  });

  group('An answer he shared', () {
    test('puts no words in the text of a page or of a state', () {
      final page = PersonAnswersPage.fromJson({
        'items': [
          {...json, 'shared': true},
        ],
      });
      final state = PersonAnswersLoaded(answers: page.items);

      expect(page.items.single.text, secret);
      expect('$page $state ${page.items.single}', isNot(contains(secret)));
    });
  });
}
