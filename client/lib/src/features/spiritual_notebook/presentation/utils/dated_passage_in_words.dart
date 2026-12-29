import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_verses_in_words.dart';

extension DatedPassageInWords on DatedPassage {
  String passageIn(Translations texts) => DayVerses(
    book: book,
    bookName: bookName,
    chapter: chapter,
    fromVerse: fromVerse,
    toVerse: toVerse,
  ).passageIn(texts);
}
