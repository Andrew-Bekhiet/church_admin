import 'package:church_admin/church_admin.dart';

enum ReadingRangeError {
  outsideBook;

  String messageFor(BibleBook book) => switch (this) {
    outsideBook =>
      '${book.name} فيه ${book.chapters.inArabicDigits} إصحاح: '
          'اكتب من ${1.inArabicDigits} لـ ${book.chapters.inArabicDigits}',
  };
}
