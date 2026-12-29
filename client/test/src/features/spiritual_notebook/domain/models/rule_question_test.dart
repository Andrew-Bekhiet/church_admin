import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const written = <String, dynamic>{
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
  const standing = <String, dynamic>{
    'key': 'q_00000001',
    'type': 'check',
    'target': 1,
    'core': false,
    'title': 'إيه أكتر آية أثّرت فيك النهارده؟',
    'question': {
      'text': 'إيه أكتر آية أثّرت فيك النهارده؟',
      'answer_kind': 'verse_text',
      'visibility': 'private',
      'counts_in_points': false,
    },
  };

  group('A question of a rule', () {
    test('on some days goes back as it was, beside its neighbours', () {
      const prayer = {'key': 'prayer_prime', 'type': 'check', 'target': 1};
      final rule = RuleView.fromJson(const {
        'weekdays': [
          {
            'weekday': 1,
            'items': [prayer, written],
          },
          {
            'weekday': 4,
            'items': [standing, prayer],
          },
        ],
      });

      final sent = [
        for (final day in RuleWeek.of(rule.ownPart.weekdays).weekdays)
          day.toWriteJson(),
      ];

      const sentPrayer = {'key': 'prayer_prime', 'target': 1};
      expect(sent, [
        {'weekday': 0, 'items': <Json>[]},
        {
          'weekday': 1,
          'items': [
            sentPrayer,
            {
              'key': 'q_0a1b2c3d',
              'target': 1,
              'question': {
                'text': 'موقف حسّيت فيه بربنا؟',
                'answer_kind': 'text',
                'visibility': 'shared',
                'counts_in_points': true,
              },
            },
          ],
        },
        {'weekday': 2, 'items': <Json>[]},
        {'weekday': 3, 'items': <Json>[]},
        {
          'weekday': 4,
          'items': [
            {
              'key': 'q_00000001',
              'target': 1,
              'question': {
                'visibility': 'private',
                'counts_in_points': false,
              },
            },
            sentPrayer,
          ],
        },
        {'weekday': 5, 'items': <Json>[]},
        {'weekday': 6, 'items': <Json>[]},
      ]);
    });

    test('with words this version does not know reads as written and '
        'private', () {
      final item = RuleItem.fromJson(const {
        'key': 'q_0a1b2c3d',
        'question': {
          'text': 'سؤال',
          'answer_kind': 'voice',
          'visibility': 'friends',
        },
      });

      expect(item.question?.answerKind, AnswerKind.text);
      expect(item.question?.visibility, AnswerVisibility.private);
    });

    test("is the Core's own up to q_000000ff and no further", () {
      bool isStanding(String key) =>
          RuleItem.fromJson({'key': key}).isStandingQuestion;

      expect(
        (isStanding('q_000000ff'), isStanding('q_00000100')),
        (true, false),
      );
    });

    test('is asked the same on every day that has it', () {
      final item = RuleItem.fromJson(written);
      final week = RuleWeek.of([
        for (int day = 0; day < DateTime.daysPerWeek; day++)
          RuleWeekday(weekday: day, items: [if (day < 3) item]),
      ]);
      const edited = RuleQuestion(
        text: 'إيه اللي فرّحك؟',
        answerKind: AnswerKind.text,
        visibility: AnswerVisibility.private,
        countsInPoints: false,
      );

      final next = week.withEdit(
        SetRuleQuestion(item, edited, const {
          CoreWeekday.monday,
          CoreWeekday.friday,
        }),
      );

      expect(
        next
            .itemWith(item.key)
            ?.itemByDay
            .map(
              (day, held) => MapEntry(day, (held.question, held.title)),
            ),
        {
          CoreWeekday.monday: (edited, edited.text),
          CoreWeekday.friday: (edited, edited.text),
        },
      );
    });
  });

  group("A servant's own items", () {
    test('are read apart and never enter what a follower writes back', () {
      final rule = RuleView.fromJson(const {
        'source': 'personal',
        'set_by': {'kind': 'account'},
        'weekdays': [
          {
            'weekday': 0,
            'items': [
              {'key': 'prayer_prime', 'type': 'check', 'target': 1},
              {
                'key': 'c_11111111',
                'target': 1,
                'source': {'kind': 'own'},
              },
            ],
          },
        ],
        'own_weekdays': [
          {
            'weekday': 0,
            'items': [
              {
                'key': 'c_0a1b2c3d',
                'type': 'check',
                'target': 1,
                'title': 'زيارة مريض',
                'source': {'kind': 'own'},
              },
            ],
          },
        ],
      });

      expect(
        rule.ownItemsWeekdays.single.items.single.source?.kind,
        RuleSource.own,
      );
      expect(
        [
          for (final day
              in rule
                  .ruleFrom(const CairoDay(year: 2026, month: 12, day: 26))
                  .ownPart
                  .weekdays)
            for (final item in day.items) item.key,
        ],
        ['prayer_prime'],
      );
      expect(
        [for (final grouped in rule.ownPart.items) grouped.key],
        [
          'prayer_prime',
        ],
      );
    });

    test('are tagged as added by himself', () {
      expect(
        ItemSource.fromJson(const {'kind': 'own'}).tagIn(t),
        'ضافه لنفسه',
      );
    });

    test("of a kind this version does not know read as the stage's", () {
      expect(
        ItemSource.fromJson(const {'kind': 'neighbour'}).kind,
        RuleSource.program,
      );
    });
  });
}
