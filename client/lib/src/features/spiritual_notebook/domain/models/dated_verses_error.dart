import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';

enum DatedVersesError {
  noDates,
  noDate,
  beforeFirstDay,
  afterLastDay,
  dateTaken,
  noBook,
  chapterOutside,
  verseOutside,
  toBeforeFrom,
  messageTooLong,
  messageUnreadable;

  String messageFor({
    required DatedVersesWindow window,
    BibleBook? book,
    int? lastVerse,
  }) => switch (this) {
    noDates => 'ضيف يوم واحد على الأقل',
    noDate => 'اختار التاريخ',
    beforeFirstDay =>
      'اختار من ${window.first.dayInWordsFrom(CairoDay.today())} أو بعده',
    afterLastDay => 'آخر يوم ينفع ${window.last.dayNameMonthAndYear}',
    dateTaken => 'التاريخ ده متضاف قبل كده',
    noBook => 'اختار السفر',
    chapterOutside => SplitVersesError.chapterOutside.messageFor(book),
    verseOutside => switch (lastVerse) {
      final last? => 'اكتب من ${1.inArabicDigits} لـ ${last.inArabicDigits}',
      null => 'اكتب رقم الآية',
    },
    toBeforeFrom => 'آخر آية قبل أول آية',
    messageTooLong => SplitVersesError.messageTooLong.messageFor(book),
    messageUnreadable => SplitVersesError.messageUnreadable.messageFor(book),
  };
}
