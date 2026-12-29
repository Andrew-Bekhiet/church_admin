import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_range_error.dart';

extension ReadingRangeErrorInWords on ReadingRangeError {
  String messageIn(Translations texts, BibleBook book) => switch (this) {
    ReadingRangeError.outsideBook =>
      texts.notebookRules.readingItem.outsideBook(
        book: book.name,
        chapters: texts.notebookRules.readingItem.chaptersInBook(
          count: book.chapters,
        ),
        first: 1,
        last: book.chapters,
      ),
    ReadingRangeError.startAfterEnd =>
      texts.notebookRules.readingItem.startAfterEnd,
  };
}
