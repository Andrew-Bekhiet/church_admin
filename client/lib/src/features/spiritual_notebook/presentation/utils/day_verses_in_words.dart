import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_verses.dart';

extension DayVersesInWords on DayVerses {
  String passageIn(Translations texts) => fromVerse == toVerse
      ? texts.notebookVerses.passage(
          book: bookName ?? book,
          chapter: chapter,
          verse: fromVerse,
        )
      : texts.notebookVerses.passageRange(
          book: bookName ?? book,
          chapter: chapter,
          from: fromVerse,
          to: toVerse,
        );
}
