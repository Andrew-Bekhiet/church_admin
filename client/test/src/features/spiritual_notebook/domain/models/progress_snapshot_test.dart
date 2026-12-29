import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const noTree = TreeSnapshot(
    stage: 0,
    daysOnTree: 0,
    thirst: TreeThirst(level: 0, state: TreeThirstState.none),
    thirsty: false,
    dead: false,
  );

  group('ProgressSnapshot', () {
    test('reads every field of the progress the Core answers', () {
      final progress = ProgressSnapshot.fromJson(const {
        'streak': 4,
        'longest_streak': 9,
        'level': 2,
        'part': 3,
        'complete_days': 50,
        'days_needed': 60,
        'streak_milestone': 5,
        'tree': {'stage': 2},
      });

      expect(
        progress,
        const ProgressSnapshot(
          streak: 4,
          longestStreak: 9,
          level: 2,
          part: 3,
          completeDays: 50,
          daysNeeded: 60,
          streakMilestone: 5,
          tree: TreeSnapshot(
            stage: 2,
            daysOnTree: 0,
            thirst: TreeThirst(level: 0, state: TreeThirstState.none),
            thirsty: false,
            dead: false,
          ),
        ),
      );
    });

    test('a progress the Core answers with no fields is the first part of '
        'the first level, with no tree', () {
      expect(
        ProgressSnapshot.fromJson(const {}),
        const ProgressSnapshot(
          streak: 0,
          longestStreak: 0,
          level: 1,
          part: 1,
          completeDays: 0,
          daysNeeded: 120,
          tree: noTree,
        ),
      );
    });

    test('a tree that is not an object reads as no tree', () {
      expect(ProgressSnapshot.fromJson(const {'tree': 'oak'}).tree, noTree);
    });
  });

  group('TreeSnapshot', () {
    test('reads every field of the tree the Core answers', () {
      final tree = TreeSnapshot.fromJson(const {
        'stage': 3,
        'shape': 'olive',
        'shape_part': 1,
        'shape_parts': 4,
        'endures_days': 2,
        'days_on_tree': 40,
        'next_stage_from': 60,
        'thirst': {
          'level': 2,
          'state': 'last_day',
          'hours': 30,
          'since': '2026-12-01T10:00:00Z',
          'dies_at': '2026-12-02T10:00:00Z',
        },
        'thirsty': true,
        'dead': true,
        'planted_on': '2026-10-01',
      });

      expect(
        tree,
        TreeSnapshot(
          stage: 3,
          shape: 'olive',
          shapePart: 1,
          shapeParts: 4,
          enduresDays: 2,
          daysOnTree: 40,
          nextStageFrom: 60,
          thirst: TreeThirst(
            level: 2,
            state: TreeThirstState.lastDay,
            hours: 30,
            since: DateTime.utc(2026, 12, 1, 10),
            diesAt: DateTime.utc(2026, 12, 2, 10),
          ),
          thirsty: true,
          dead: true,
          plantedOn: '2026-10-01',
        ),
      );
    });

    test('a tree the Core answers with no fields is no tree', () {
      expect(TreeSnapshot.fromJson(const {}), noTree);
    });

    test('with no thirst object, the thirst is read from the tree itself', () {
      final tree = TreeSnapshot.fromJson(const {
        'thirst_level': 1,
        'thirst_state': 'thirsty',
      });

      expect(
        tree.thirst,
        const TreeThirst(level: 1, state: TreeThirstState.thirsty),
      );
    });
  });

  group('TreeThirst', () {
    test('a state this version does not know reads as no tree, and times '
        'that are not times as none', () {
      final thirst = TreeThirst.fromJson(const {
        'state': 'blooming',
        'since': 'yesterday',
        'dies_at': 'soon',
      });

      expect(
        thirst,
        const TreeThirst(level: 0, state: TreeThirstState.none),
      );
    });
  });
}
