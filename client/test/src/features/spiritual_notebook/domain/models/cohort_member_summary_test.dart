import 'dart:convert';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_tree.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cohort_member_tree_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

/// A class list row as the Core sends it, and as an older Core without
/// `days_7d`, `tree` and `display_name` sends it.
void main() {
  group('CohortMemberSummary.fromJson', () {
    final coreJoiner = CohortMemberSummary.fromJson(
      jsonDecode('''
        { "person_ref": "core:0193b1c2-9a41-7e22-b310-4c5d6e7f8091",
          "linked": true, "marked_today": true, "complete_days_7d": 3,
          "days_7d": [false, false, false, false, true, true, true],
          "tree": { "stage": 2, "shape": "seed", "thirst_level": 13,
                    "thirsty_since": "2026-11-24T22:00:00.000Z" },
          "display_name": "كاترين فادي لطيف",
          "streak": 2, "level": 1, "part": 1, "needs_encouragement": false,
          "tree_thirst_state": "last_day", "last_communion": null }
        ''') as Map<String, dynamic>,
    );
    final fromOlderCore = CohortMemberSummary.fromJson(
      jsonDecode('''
        { "person_ref": "5512", "linked": true, "marked_today": true,
          "complete_days_7d": 5, "streak": 9, "level": 1, "part": 2,
          "needs_encouragement": false, "tree_thirst_state": "watered",
          "last_communion": "2026-11-22" }
        ''') as Map<String, dynamic>,
    );

    test('reads the last seven days, oldest first', () {
      expect(coreJoiner.lastDays, [
        false,
        false,
        false,
        false,
        true,
        true,
        true,
      ]);
    });

    test('reads the tree, with when its thirst began', () {
      expect(
        coreJoiner.tree,
        CohortMemberTree(
          stage: 2,
          shape: 'seed',
          thirstySince: DateTime.utc(2026, 11, 24, 22),
        ),
      );
    });

    test('reads the name a class-link joiner wrote', () {
      expect(coreJoiner.displayName, 'كاترين فادي لطيف');
    });

    test('from an older Core, has no days, no tree and no name', () {
      expect(fromOlderCore.lastDays, isEmpty);
      expect(fromOlderCore.tree, isNull);
      expect(fromOlderCore.displayName, isNull);
    });

    test('from an older Core, today counts as done once he marked', () {
      expect(fromOlderCore.completedToday, isTrue);
    });

    test('days that are not seven are left out rather than misread', () {
      final summary = CohortMemberSummary.fromJson(const {
        'person_ref': '5512',
        'days_7d': [true, false, true],
      });

      expect(summary.lastDays, isEmpty);
    });

    test('a blank name counts as none', () {
      final summary = CohortMemberSummary.fromJson(const {
        'person_ref': 'core:a',
        'display_name': '  ',
      });

      expect(summary.displayName, isNull);
    });

    test('today is done only when its day is complete', () {
      final markedNotComplete = CohortMemberSummary.fromJson(const {
        'person_ref': '5512',
        'marked_today': true,
        'days_7d': [true, true, true, true, true, true, false],
      });

      expect(markedNotComplete.completedToday, isFalse);
    });
  });

  group('CohortMemberTree.thirstyForIn', () {
    // 22:00 UTC on 29 November is midnight on 30 November in Cairo.
    final thirstySince = DateTime.utc(2026, 11, 29, 22);
    final thirsty = CohortMemberTree(stage: 2, thirstySince: thirstySince);

    test('a watered tree is not thirsty for any time', () {
      const watered = CohortMemberTree(stage: 3);

      expect(
        watered.thirstyForIn(
          t,
          today: const CairoDay(year: 2026, month: 12, day: 2),
        ),
        isNull,
      );
    });

    test('counts the Cairo days since the thirst began', () {
      expect(
        thirsty.thirstyForIn(
          t,
          today: const CairoDay(year: 2026, month: 12, day: 2),
        ),
        'يومين',
      );
    });

    test('says «النهارده» on the Cairo day the thirst began', () {
      expect(
        thirsty.thirstyForIn(
          t,
          today: const CairoDay(year: 2026, month: 11, day: 30),
        ),
        'النهارده',
      );
    });
  });
}
