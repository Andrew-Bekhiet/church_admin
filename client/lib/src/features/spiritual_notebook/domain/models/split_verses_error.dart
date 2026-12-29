import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';

enum SplitVersesError {
  chapterOutside,
  perDayOutside,
  noDay,
  messageTooLong,
  messageUnreadable;

  static const int maxPerDay = 50;
  static const int maxMessageLength = 200;

  String messageFor(BibleBook? book) => switch (this) {
    chapterOutside => '${book?.name ?? ''}: ${_range(book?.chapters ?? 1)}',
    perDayOutside => _range(maxPerDay),
    noDay => t.notebook.invalid.noDay,
    messageTooLong => t.notebookVerses.sheet.messageTooLong(
      max: maxMessageLength,
    ),
    messageUnreadable => t.notebookVerses.sheet.messageUnreadable,
  };

  String _range(int last) =>
      t.notebook.invalid.outsideRange(first: 1, last: last);
}
