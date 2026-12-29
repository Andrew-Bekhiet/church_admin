import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/split_verses_error_in_words.dart';

extension DatedVersesErrorInWords on DatedVersesError {
  String messageFor({
    required DatedVersesWindow window,
    BibleBook? book,
    int? lastVerse,
  }) => switch (this) {
    DatedVersesError.noDates => t.notebookVerses.datedError.noDates,
    DatedVersesError.noDate => t.notebookVerses.dated.pickDate,
    DatedVersesError.beforeFirstDay =>
      t.notebookVerses.datedError.beforeFirstDay(
        day: window.first.dayInWordsFrom(CairoDay.today()),
      ),
    DatedVersesError.afterLastDay => t.notebookVerses.datedError.afterLastDay(
      day: window.last.dayNameMonthAndYear,
    ),
    DatedVersesError.dateTaken => t.notebookVerses.datedError.dateTaken,
    DatedVersesError.noBook => t.notebookVerses.datedError.noBook,
    DatedVersesError.chapterOutside =>
      SplitVersesError.chapterOutside.messageIn(t, book),
    DatedVersesError.verseOutside => switch (lastVerse) {
      final last? => t.notebook.invalid.outsideRange(first: 1, last: last),
      null => t.notebookVerses.datedError.noVerse,
    },
    DatedVersesError.toBeforeFrom => t.notebookVerses.datedError.toBeforeFrom,
    DatedVersesError.messageTooLong =>
      SplitVersesError.messageTooLong.messageIn(t, book),
    DatedVersesError.messageUnreadable =>
      SplitVersesError.messageUnreadable.messageIn(t, book),
  };
}
