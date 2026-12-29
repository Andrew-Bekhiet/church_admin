import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InboxPage', () {
    test('reads every field of the inbox the Core answers', () {
      final page = InboxPage.fromJson(const {
        'items': [
          {
            'id': 'inbox-1',
            'kind': 'medal',
            'title': 'وسام جديد',
            'body': 'خدت وسام',
            'data': {'medal': 'streak_7'},
            'created_at': '2026-12-01T10:00:00Z',
            'read_at': '2026-12-01T11:00:00Z',
          },
        ],
        'next_cursor': 'cursor-2',
        'unread_count': 3,
      });

      expect(
        page,
        InboxPage(
          items: [
            InboxItem(
              id: 'inbox-1',
              kind: 'medal',
              title: 'وسام جديد',
              body: 'خدت وسام',
              data: const {'medal': 'streak_7'},
              createdAt: DateTime.utc(2026, 12, 1, 10),
              readAt: DateTime.utc(2026, 12, 1, 11),
            ),
          ],
          nextCursor: 'cursor-2',
          unreadCount: 3,
        ),
      );
    });

    test('an inbox the Core answers with no fields is empty and all read', () {
      expect(
        InboxPage.fromJson(const {}),
        const InboxPage(items: [], unreadCount: 0),
      );
    });

    test('entries that are not objects are skipped, and items of the wrong '
        'shape read as none', () {
      expect(
        InboxPage.fromJson(const {
          'items': ['inbox-1', <String, dynamic>{}],
        }).items,
        const [InboxItem(id: '', kind: '', title: '', body: '', data: {})],
      );
      expect(InboxPage.fromJson(const {'items': 'inbox-1'}).items, isEmpty);
    });

    test('an item with data that is not an object and times that are not '
        'times reads them as none', () {
      final item = InboxItem.fromJson(const {
        'data': ['medal'],
        'created_at': 'yesterday',
        'read_at': 'never',
      });

      expect(item.data, isEmpty);
      expect(item.createdAt, isNull);
      expect(item.isRead, isFalse);
    });
  });
}
