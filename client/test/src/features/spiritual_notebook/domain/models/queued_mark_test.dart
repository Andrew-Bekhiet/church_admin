import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QueuedMark', () {
    final mark = QueuedMark(
      opId: 'op-1',
      profileId: 'p-1',
      day: '2026-12-01',
      item: 'bible',
      value: 2,
      createdAt: DateTime.utc(2026, 12, 1, 8),
    );

    test('is kept on the device with its time in UTC', () {
      expect(
        QueuedMark(
          opId: 'op-1',
          profileId: 'p-1',
          day: '2026-12-01',
          item: 'bible',
          value: 2,
          createdAt: DateTime.utc(2026, 12, 1, 8).toLocal(),
        ).toJson(),
        {
          'op_id': 'op-1',
          'profile_id': 'p-1',
          'day': '2026-12-01',
          'item': 'bible',
          'value': 2,
          'created_at': '2026-12-01T08:00:00.000Z',
        },
      );
    });

    test('reads back as it was kept', () {
      expect(QueuedMark.fromJson(mark.toJson()), mark);
    });

    test('a mark kept with no fields, or a time that is not a time, reads '
        'as made at the epoch', () {
      expect(
        QueuedMark.fromJson(const {'created_at': 'yesterday'}),
        QueuedMark(
          opId: '',
          profileId: '',
          day: '',
          item: '',
          value: 0,
          createdAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        ),
      );
    });
  });
}
