import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';

extension ReadingSpecInWords on ReadingSpec {
  /// Its chapters in words («من إصحاح ١ لحد ٢٨»).
  String chaptersIn(Translations texts) =>
      texts.notebookRules.item.chapterRange(
        from: fromChapter.inArabicDigits,
        to: toChapter.inArabicDigits,
      );

  /// A day's reading: its book and chapters («أعمال الرسل ٣», «أعمال الرسل ٣
  /// لحد ٤»).
  String dayIn(Translations texts) {
    final chapters = fromChapter == toChapter
        ? fromChapter.inArabicDigits
        : texts.notebookRules.item.dayChapters(
            from: fromChapter.inArabicDigits,
            to: toChapter.inArabicDigits,
          );

    return '${bookName ?? book} $chapters';
  }
}
