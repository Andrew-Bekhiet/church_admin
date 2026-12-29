import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_verses_error.dart';

extension SplitVersesErrorInWords on SplitVersesError {
  String messageIn(Translations texts, BibleBook? book) => switch (this) {
    SplitVersesError.chapterOutside =>
      '${book?.name ?? ''}: ${_rangeIn(texts, book?.chapters ?? 1)}',
    SplitVersesError.perDayOutside => _rangeIn(
      texts,
      SplitVersesError.maxPerDay,
    ),
    SplitVersesError.noDay => texts.notebook.invalid.noDay,
    SplitVersesError.messageTooLong =>
      texts.notebookVerses.sheet.messageTooLong(
        max: SplitVersesError.maxMessageLength,
      ),
    SplitVersesError.messageUnreadable =>
      texts.notebookVerses.sheet.messageUnreadable,
  };

  String _rangeIn(Translations texts, int last) =>
      texts.notebook.invalid.outsideRange(first: 1, last: last);
}
