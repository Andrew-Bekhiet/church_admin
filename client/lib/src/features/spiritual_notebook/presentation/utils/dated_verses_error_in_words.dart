import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';

extension DatedVersesErrorInWords on DatedVersesError {
  String messageFor({
    required DatedVersesWindow window,
    BibleBook? book,
    int? lastVerse,
  }) => switch (this) {
    DatedVersesError.noDates => 'ضيف يوم واحد على الأقل',
    DatedVersesError.noDate => 'اختار التاريخ',
    DatedVersesError.beforeFirstDay =>
      'اختار من ${window.first.dayInWordsFrom(CairoDay.today())} أو بعده',
    DatedVersesError.afterLastDay =>
      'آخر يوم ينفع ${window.last.dayNameMonthAndYear}',
    DatedVersesError.dateTaken => 'التاريخ ده متضاف قبل كده',
    DatedVersesError.noBook => 'اختار السفر',
    DatedVersesError.chapterOutside =>
      SplitVersesError.chapterOutside.messageFor(book),
    DatedVersesError.verseOutside => switch (lastVerse) {
      final last? => 'اكتب من ${1.inArabicDigits} لـ ${last.inArabicDigits}',
      null => 'اكتب رقم الآية',
    },
    DatedVersesError.toBeforeFrom => 'آخر آية قبل أول آية',
    DatedVersesError.messageTooLong =>
      SplitVersesError.messageTooLong.messageFor(book),
    DatedVersesError.messageUnreadable =>
      SplitVersesError.messageUnreadable.messageFor(book),
  };
}
