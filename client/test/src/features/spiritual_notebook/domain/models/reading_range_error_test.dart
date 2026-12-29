import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (chapters, counted) in [
    (1, 'إصحاح واحد'),
    (2, 'إصحاحين'),
    (4, '٤ إصحاحات'),
    (28, '٢٨ إصحاح'),
    (150, '١٥٠ إصحاح'),
  ]) {
    test('a book of $chapters chapters is counted as «$counted»', () {
      final book = BibleBook(
        code: 'ACT',
        name: 'السفر',
        chapters: chapters,
        testament: BibleTestament.newTestament,
      );

      expect(
        ReadingRangeError.outsideBook.messageFor(book),
        startsWith('السفر فيه $counted: '),
      );
    });
  }
}
