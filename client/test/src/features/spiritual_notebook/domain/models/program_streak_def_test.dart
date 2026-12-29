import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_streak_def.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProgramStreakDef', () {
    final streak = ProgramStreakDef.fromJson(const {
      'counted_items': ['prayer_prime', 'bible'],
      'milestones': {
        'first': [5, 15, 25],
        'every': 10,
      },
    });

    test('reads the counted items and milestones of the program', () {
      expect(streak.countedItems, ['prayer_prime', 'bible']);
      expect(streak.firstMilestones, [5, 15, 25]);
      expect(streak.milestoneEvery, 10);
    });

    test('the first milestones are read in order, skipping what is not a '
        'number', () {
      final streak = ProgramStreakDef.fromJson(const {
        'milestones': {
          'first': [25, 'soon', 5, 15],
        },
      });

      expect(streak.firstMilestones, [5, 15, 25]);
    });

    test('counted items and milestones of the wrong shape read as none', () {
      final streak = ProgramStreakDef.fromJson(const {
        'counted_items': 'bible',
        'milestones': [7],
      });

      expect(
        streak,
        const ProgramStreakDef(
          countedItems: [],
          firstMilestones: [],
          milestoneEvery: 0,
        ),
      );
    });

    test('the next milestone is the first one above the streak', () {
      expect(streak.nextMilestoneAfter(0), 5);
      expect(streak.nextMilestoneAfter(5), 15);
    });

    test('past the first milestones, one comes every N days', () {
      expect(streak.nextMilestoneAfter(25), 35);
      expect(streak.nextMilestoneAfter(36), 45);
    });

    test('with no repeat, nothing follows the last milestone', () {
      final once = ProgramStreakDef.fromJson(const {
        'milestones': {
          'first': [7],
          'every': 0,
        },
      });

      expect(once.nextMilestoneAfter(7), isNull);
    });
  });

  group('ProgramCatalog', () {
    test("reads the program's streak milestones", () {
      final program = ProgramCatalog.fromJson(const {
        'id': 'servant-program',
        'streak': {
          'counted_items': ['bible'],
          'milestones': {
            'first': [7],
            'every': 30,
          },
        },
      });

      expect(program.streak.nextMilestoneAfter(7), 37);
    });

    test('a program with no streak celebrates no milestone', () {
      final program = ProgramCatalog.fromJson(const {'id': 'servant-program'});

      expect(program.streak.nextMilestoneAfter(0), isNull);
    });
  });
}
