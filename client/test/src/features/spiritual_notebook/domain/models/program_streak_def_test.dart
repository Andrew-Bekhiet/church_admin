import 'package:church_admin/church_admin.dart';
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

      expect(
        program.streak,
        const ProgramStreakDef(
          countedItems: ['bible'],
          firstMilestones: [7],
          milestoneEvery: 30,
        ),
      );
    });

    test('a program with no streak celebrates no milestone', () {
      final program = ProgramCatalog.fromJson(const {'id': 'servant-program'});

      expect(
        program.streak,
        const ProgramStreakDef(
          countedItems: [],
          firstMilestones: [],
          milestoneEvery: 0,
        ),
      );
    });
  });
}
