import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';

enum ReadingRangeError {
  outsideBook,
  startAfterEnd;

  String messageFor(BibleBook book) => switch (this) {
    outsideBook => t.notebookRules.readingItem.outsideBook(
      book: book.name,
      chapters: t.notebookRules.readingItem.chaptersInBook(
        count: book.chapters,
      ),
      first: 1,
      last: book.chapters,
    ),
    startAfterEnd => t.notebookRules.readingItem.startAfterEnd,
  };
}
