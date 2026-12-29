import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationPref', () {
    test('reads a switch the Core answers, off when it sends nothing', () {
      expect(
        NotificationPref.fromJson(const {
          'kind': 'medal',
          'enabled': true,
          'time': '20:00',
        }),
        const NotificationPref(kind: 'medal', enabled: true, time: '20:00'),
      );
      expect(
        NotificationPref.fromJson(const {}),
        const NotificationPref(kind: '', enabled: false),
      );
    });

    test('is written with its time only when it has one', () {
      expect(
        const NotificationPref(
          kind: 'medal',
          enabled: true,
          time: '20:00',
        ).toWriteJson(),
        {'kind': 'medal', 'enabled': true, 'time': '20:00'},
      );
      expect(
        const NotificationPref(kind: 'medal', enabled: false).toWriteJson(),
        {'kind': 'medal', 'enabled': false},
      );
    });
  });

  group('ItemReminder', () {
    test('reads a reminder the Core answers, off when it sends nothing', () {
      expect(
        ItemReminder.fromJson(const {
          'key': 'bible',
          'enabled': true,
          'time': '21:00',
          'default_time': '20:00',
        }),
        const ItemReminder(
          key: 'bible',
          enabled: true,
          time: '21:00',
          defaultTime: '20:00',
        ),
      );
      expect(
        ItemReminder.fromJson(const {}),
        const ItemReminder(key: '', enabled: false),
      );
    });

    test("is written with his own time, even none, and never the program's "
        'default', () {
      expect(
        const ItemReminder(
          key: 'bible',
          enabled: true,
          defaultTime: '20:00',
        ).toWriteJson(),
        {'key': 'bible', 'enabled': true, 'time': null},
      );
    });
  });
}
