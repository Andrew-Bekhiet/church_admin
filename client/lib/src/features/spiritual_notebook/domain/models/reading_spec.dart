import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// A reading from the Bible in a rule (an item whose key starts with `r_`).
///
/// On a day it holds that day's chapters; in a rule, the whole range and
/// the day it starts, which a save sends back unchanged.
class ReadingSpec extends Equatable {
  /// The most chapters a day a reading may ask.
  static const int maxChaptersPerDay = 10;

  /// The book's code, such as `ACT`.
  final String book;

  /// The book's Arabic name, which the Core sends and never reads back.
  final String? bookName;
  final int fromChapter;
  final int toChapter;

  /// The first day of the reading (`YYYY-MM-DD`). A day's reading has none,
  /// and a new reading sent without it starts on the rule's first day.
  final String? startDate;

  /// Its chapters in words («من إصحاح ١ لحد ٢٨»).
  String get chaptersInWords =>
      'من إصحاح ${fromChapter.inArabicDigits} لحد ${toChapter.inArabicDigits}';

  /// A day's reading: its book and chapters («أعمال الرسل ٣», «أعمال الرسل ٣
  /// لحد ٤»).
  String get dayInWords {
    final chapters = fromChapter == toChapter
        ? fromChapter.inArabicDigits
        : '${fromChapter.inArabicDigits} لحد ${toChapter.inArabicDigits}';

    return '${bookName ?? book} $chapters';
  }

  @override
  List<Object?> get props => [
    book,
    bookName,
    fromChapter,
    toChapter,
    startDate,
  ];

  const ReadingSpec({
    required this.book,
    required this.fromChapter,
    required this.toChapter,
    this.bookName,
    this.startDate,
  });

  factory ReadingSpec.fromJson(Map<String, dynamic> json) => ReadingSpec(
    book: json['book']?.toString() ?? '',
    bookName: json['book_name']?.toString(),
    fromChapter: (json['from_chapter'] as num?)?.toInt() ?? 1,
    toChapter: (json['to_chapter'] as num?)?.toInt() ?? 1,
    startDate: json['start_date']?.toString(),
  );

  Map<String, dynamic> toWriteJson() => {
    'book': book,
    'from_chapter': fromChapter,
    'to_chapter': toChapter,
    'start_date': ?startDate,
  };

  ReadingSpec copyWith({
    int? fromChapter,
    int? toChapter,
    String? startDate,
  }) => ReadingSpec(
    book: book,
    bookName: bookName,
    fromChapter: fromChapter ?? this.fromChapter,
    toChapter: toChapter ?? this.toChapter,
    startDate: startDate ?? this.startDate,
  );
}
