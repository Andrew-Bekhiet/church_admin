import 'dart:convert';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_grade.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_progress.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/locked_medal_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_collection_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_condition_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_condition_type_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/medal_fixtures.dart';

void main() {
  group('MedalCollection', () {
    test('reads every field the Core sends for an earned and a locked '
        'medal', () {
      final medals = MedalCollection.fromJson(
        jsonDecode('''
          { "earned": [ { "key": "streak_7", "category": "streak",
                          "grade": "bronze", "awarded_on": "2026-11-21" } ],
            "locked": [ { "key": "streak_30", "category": "streak",
                          "grade": "silver",
                          "condition": { "type": "longest_streak", "at_least": 30 },
                          "progress": { "value": 9, "goal": 30 } } ] }
          ''') as Map<String, dynamic>,
      );

      expect(
        medals,
        const MedalCollection(
          earned: [MedalFixtures.streak7],
          locked: [MedalFixtures.streak30],
        ),
      );
    });

    test('a locked medal the Core cannot measure has no progress', () {
      final medals = MedalCollection.fromJson(
        jsonDecode('''
          { "earned": [],
            "locked": [ { "key": "level_8", "category": "level",
                          "grade": "diamond",
                          "condition": { "type": "level", "at_least": 8 },
                          "progress": null } ] }
          ''') as Map<String, dynamic>,
      );

      expect(medals.locked.single.progress, isNull);
      expect(medals.locked.single.remainingIn(t), isNull);
    });

    test('a key, category, grade and condition this app does not know still '
        'read', () {
      final medals = MedalCollection.fromJson(
        jsonDecode('''
          { "earned": [ { "key": "a_medal_added_later", "category": "prayers",
                          "grade": "platinum", "awarded_on": "soon" } ],
            "locked": [ { "key": "another_later", "category": "prayers",
                          "grade": "platinum",
                          "condition": { "type": "prayers", "at_least": 40 },
                          "progress": { "value": 4, "goal": 40 } } ] }
          ''') as Map<String, dynamic>,
      );
      final earned = medals.earned.single;
      final locked = medals.locked.single;

      expect(earned.definition, CoreMedal.unknown);
      expect(earned.category, MedalCategory.other);
      expect(earned.grade, isNull);
      expect(earned.awardedOn, isNull);
      expect(locked.condition?.type, isNull);
      expect(locked.earnedByIn(t), 'وسام من النوتة الروحية.');
    });

    test('the last earned medal is the one earned on the latest day', () {
      expect(MedalFixtures.some.lastEarned, MedalFixtures.complete10);
    });

    test('of two medals earned the same day, the later in the Core order is '
        'the last earned', () {
      const sameDay = EarnedMedal(
        key: 'complete_10',
        category: MedalCategory.completeDays,
        grade: MedalGrade.bronze,
        awardedOn: CairoDay(year: 2026, month: 11, day: 21),
      );

      expect(
        const MedalCollection(
          earned: [MedalFixtures.streak7, sameDay],
          locked: [],
        ).lastEarned,
        sameDay,
      );
    });

    test('the next medal is the locked one closest to its goal', () {
      expect(MedalFixtures.some.next, MedalFixtures.complete50);
    });

    test('of two locked medals as close to their goals, the first in the '
        'Core order is the next', () {
      const asClose = LockedMedal(
        key: 'level_2',
        category: MedalCategory.level,
        grade: MedalGrade.silver,
        progress: MedalProgress(value: 3, goal: 10),
      );

      expect(
        const MedalCollection(
          earned: [],
          locked: [MedalFixtures.streak30, asClose],
        ).next,
        MedalFixtures.streak30,
      );
    });

    test('a locked medal with progress comes next before one without', () {
      const unmeasured = LockedMedal(
        key: 'tree_big',
        category: MedalCategory.tree,
        grade: MedalGrade.gold,
      );

      expect(
        const MedalCollection(
          earned: [],
          locked: [unmeasured, MedalFixtures.level8],
        ).next,
        MedalFixtures.level8,
      );
    });

    test('with nothing locked there is no next medal', () {
      expect(
        const MedalCollection(
          earned: [MedalFixtures.streak7],
          locked: [],
        ).next,
        isNull,
      );
    });

    test('the summary line counts the earned of all and names the next', () {
      expect(
        MedalFixtures.some.summaryIn(t),
        '٢ من ٥ وسام · الجاي: ${MedalFixtures.complete50.nameIn(t)}',
      );
    });

    test('the categories come in their own order, the earned medals first', () {
      expect(MedalFixtures.some.byCategory, {
        MedalCategory.streak: [MedalFixtures.streak7, MedalFixtures.streak30],
        MedalCategory.completeDays: [
          MedalFixtures.complete10,
          MedalFixtures.complete50,
        ],
        MedalCategory.level: [MedalFixtures.level8],
      });
    });
  });

  group('MedalConditionType', () {
    test('what earns a known medal reads as the catalog words it', () {
      for (final (key, condition) in [
        ('streak_7', MedalConditionType.longestStreak.earnedByIn(t, 7)),
        ('streak_365', MedalConditionType.longestStreak.earnedByIn(t, 365)),
        ('complete_10', MedalConditionType.completeDays.earnedByIn(t, 10)),
        ('complete_50', MedalConditionType.completeDays.earnedByIn(t, 50)),
        ('fruit_1', MedalConditionType.fruits.earnedByIn(t, 1)),
        ('level_2', MedalConditionType.level.earnedByIn(t, 2)),
        ('level_8', MedalConditionType.level.earnedByIn(t, 8)),
      ]) {
        expect(
          condition,
          t.notebookMedals.description(medal: CoreMedal.of(key)),
          reason: key,
        );
      }
    });

    test('what is left reads with Arabic count words', () {
      expect(MedalConditionType.longestStreak.amountIn(t, 1), 'يوم');
      expect(MedalConditionType.longestStreak.amountIn(t, 2), 'يومين');
      expect(MedalConditionType.completeDays.amountIn(t, 3), '٣ أيام');
      expect(MedalConditionType.completeDays.amountIn(t, 21), '٢١ يوم');
      expect(MedalConditionType.fruits.amountIn(t, 9), '٩ ثمرات');
      expect(MedalConditionType.level.amountIn(t, 6), '٦ مستويات');
    });
  });

  group('MedalCondition', () {
    test('a level condition below the first level names it in digits', () {
      for (final atLeast in [0, -1]) {
        expect(
          MedalCondition.tryFromJson({
            'type': 'level',
            'at_least': atLeast,
          })?.earnedByIn(t),
          'توصل للمستوى ${atLeast.inArabicDigits}.',
          reason: '$atLeast',
        );
      }
    });

    test('a level condition with no at_least reads as level ٠', () {
      expect(
        MedalCondition.tryFromJson(const {'type': 'level'})?.earnedByIn(t),
        'توصل للمستوى ٠.',
      );
    });
  });
}
