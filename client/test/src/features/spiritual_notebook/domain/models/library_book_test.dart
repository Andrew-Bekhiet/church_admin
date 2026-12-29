import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LibraryBook', () {
    test('reads every field of the book the Core answers', () {
      final book = LibraryBook.fromJson(const {
        'id': 'book-1',
        'title': 'بستان الرهبان',
        'author': 'آباء البرية',
        'category': 'آباء',
        'pages': 320,
        'note': 'للخدام',
        'drive_url': 'https://drive.google.com/file/d/f-1/view',
        'drive_file_id': 'f-1',
        'stages': ['servant', 'university'],
        'added_at': '2026-12-01T10:00:00Z',
        'opened_count': 4,
        'finished_count': 1,
        'notify_text': 'كتاب جديد',
      });

      expect(
        book,
        LibraryBook(
          id: 'book-1',
          title: 'بستان الرهبان',
          author: 'آباء البرية',
          category: 'آباء',
          pages: 320,
          note: 'للخدام',
          driveUrl: 'https://drive.google.com/file/d/f-1/view',
          driveFileId: 'f-1',
          stages: const ['servant', 'university'],
          addedAt: DateTime.utc(2026, 12, 1, 10),
          openedCount: 4,
          finishedCount: 1,
          notifyText: 'كتاب جديد',
        ),
      );
    });

    test('a book the Core answers with no fields is for the whole church '
        'and opened by no one', () {
      expect(
        LibraryBook.fromJson(const {}),
        const LibraryBook(
          id: '',
          title: '',
          driveUrl: '',
          stages: [],
          openedCount: 0,
          finishedCount: 0,
        ),
      );
    });

    test('stages of the wrong shape and a time that is not a time read as '
        'none', () {
      final book = LibraryBook.fromJson(const {
        'stages': 'servant',
        'added_at': 'yesterday',
      });

      expect(book.stages, isEmpty);
      expect(book.addedAt, isNull);
    });
  });

  group('CohortInvite', () {
    test('reads the token and when it ends', () {
      expect(
        CohortInvite.fromJson(const {
          'token': 'tok-1',
          'expires_at': '2026-12-08T10:00:00Z',
        }),
        CohortInvite(token: 'tok-1', expiresAt: DateTime.utc(2026, 12, 8, 10)),
      );
    });

    test('an invite with no fields, or an end that is not a time, reads as '
        'none', () {
      expect(
        CohortInvite.fromJson(const {'expires_at': 'soon'}),
        const CohortInvite(token: ''),
      );
    });
  });
}
