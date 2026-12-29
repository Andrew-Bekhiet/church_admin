import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';

enum ReadingRangeError {
  outsideBook,
  startAfterEnd;

  static const String _locale = 'ar_EG';

  String messageFor(BibleBook book) => switch (this) {
    outsideBook =>
      '${book.name} فيه ${_chaptersOf(book)}: '
          'اكتب من ${1.inArabicDigits} لـ ${book.chapters.inArabicDigits}',
    startAfterEnd => 'إصحاح البداية لازم يكون قبل النهاية',
  };

  String _chaptersOf(BibleBook book) => Intl.plural(
    book.chapters,
    one: 'إصحاح واحد',
    two: 'إصحاحين',
    few: '${book.chapters.inArabicDigits} إصحاحات',
    other: '${book.chapters.inArabicDigits} إصحاح',
    locale: _locale,
  );
}
