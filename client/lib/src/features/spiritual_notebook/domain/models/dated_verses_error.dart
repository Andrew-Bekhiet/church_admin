import 'package:church_admin/church_admin.dart';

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
