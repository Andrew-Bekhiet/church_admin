import 'package:church_admin/src/core/utils/arabic_digits.dart';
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
    noDay => 'اختار يوم واحد على الأقل',
    messageTooLong => 'الرسالة أطول من ${maxMessageLength.inArabicDigits} حرف',
    messageUnreadable => 'في الرسالة رمز مش هينفع يتحفظ، امسحه',
  };

  String _range(int last) =>
      'اكتب من ${1.inArabicDigits} لـ ${last.inArabicDigits}';
}
