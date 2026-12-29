import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_range_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/reading_range_error_in_words.dart';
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
        ReadingRangeError.outsideBook.messageIn(t, book),
        startsWith('السفر فيه $counted: '),
      );
    });
  }
}
