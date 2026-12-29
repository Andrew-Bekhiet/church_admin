import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DayView', () {
    test('reads every field of the day the Core answers', () {
      final day = DayView.fromJson(const {
        'day': '2026-12-01',
        'editable': true,
        'complete': true,
        'items': [
          {
            'key': 'bible',
            'type': 'count',
            'target': 3,
            'value': 2,
            'core': true,
          },
        ],
        'progress': {'streak': 4},
      });

      expect(day.day, '2026-12-01');
      expect(day.editable, isTrue);
      expect(day.complete, isTrue);
      expect(day.items, const [
        DayItem(
          key: 'bible',
          type: CoreItemType.count,
          target: 3,
          value: 2,
          core: true,
        ),
      ]);
      expect(day.progress.streak, 4);
    });

    test('a day the Core answers with no fields is empty, closed and on '
        'the first level', () {
      expect(
        DayView.fromJson(const {}),
        DayView(
          day: '',
          editable: false,
          items: const [],
          complete: false,
          progress: ProgressSnapshot.fromJson(const {}),
        ),
      );
    });

    test('items that are not objects are skipped, and items or progress of '
        'the wrong shape read as none', () {
      final skipped = DayView.fromJson(const {
        'items': [
          'bible',
          {'key': 'fasting'},
        ],
      });
      final wrongShape = DayView.fromJson(const {
        'items': 'bible',
        'progress': [4],
      });

      expect(skipped.items.map((item) => item.key), ['fasting']);
      expect(wrongShape.items, isEmpty);
      expect(wrongShape.progress, ProgressSnapshot.fromJson(const {}));
    });
  });

  group('DayItem', () {
    test('an item the Core answers with no fields is an undone check with '
        'a target of one', () {
      expect(
        DayItem.fromJson(const {}),
        const DayItem(
          key: '',
          type: CoreItemType.check,
          target: 1,
          value: 0,
          core: false,
        ),
      );
    });

    test('a mark changes the value alone', () {
      const item = DayItem(
        key: 'bible',
        type: CoreItemType.count,
        target: 3,
        value: 1,
        core: true,
      );

      expect(
        item.copyWith(value: 3),
        const DayItem(
          key: 'bible',
          type: CoreItemType.count,
          target: 3,
          value: 3,
          core: true,
        ),
      );
    });
  });

  group('DayView with a question of a type this version does not know', () {
    test('keeps it a question only, not a ring or a drop of water', () {
      for (final core in [false, true]) {
        final day = DayView.fromJson({
          'day': '2026-12-22',
          'items': [
            {'key': 'q_0a1b2c3d', 'type': 'count', 'target': 1, 'core': core},
          ],
        });

        expect(day.questionItems, hasLength(1));
        expect(day.counterItems, isEmpty);
        expect(day.waterItems, isEmpty);
      }
    });
  });

  group('DayRangeItem', () {
    test('reads a day of the week strip', () {
      expect(
        DayRangeItem.fromJson(const {
          'day': '2026-12-01',
          'complete': true,
          'marked': true,
        }),
        const DayRangeItem(day: '2026-12-01', complete: true, marked: true),
      );
    });

    test('a day the Core answers with no fields is neither complete nor '
        'marked', () {
      expect(
        DayRangeItem.fromJson(const {}),
        const DayRangeItem(day: '', complete: false, marked: false),
      );
    });
  });
}
