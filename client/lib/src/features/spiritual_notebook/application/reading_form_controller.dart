import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

class ReadingFormController extends AdvancedFormController {
  final book = AdvancedFieldController<BibleBook?, ReadingRangeError>(
    initialValue: null,
  );
  late final AdvancedTextFieldController<ReadingRangeError> fromChapter =
      AdvancedTextFieldController(
        validator: (typed) =>
            _errorOf(typed, from: typed, to: toChapter.fieldValue),
      );
  late final AdvancedTextFieldController<ReadingRangeError> toChapter =
      AdvancedTextFieldController(
        validator: (typed) =>
            _errorOf(typed, from: fromChapter.fieldValue, to: typed),
      );
  final perDay = AdvancedFieldController<int, ReadingRangeError>(
    initialValue: 1,
  );

  ReadingRangeError? get rangeError {
    final errors = [fromChapter.error, toChapter.error].nonNulls;

    return errors.contains(ReadingRangeError.outsideBook)
        ? ReadingRangeError.outsideBook
        : errors.firstOrNull;
  }

  ({int from, int to})? get typedRange {
    if (book.fieldValue == null || rangeError != null) return null;

    return switch ((
      fromChapter.fieldValue.asTypedWholeNumber,
      toChapter.fieldValue.asTypedWholeNumber,
    )) {
      (final from?, final to?) => (from: from, to: to),
      _ => null,
    };
  }

  /// What the fields say, kept inside the book for a slider to draw.
  ({int from, int to}) get sliderRange {
    final last = book.fieldValue?.chapters ?? 1;
    final from = (fromChapter.fieldValue.asTypedWholeNumber ?? 1).clamp(
      1,
      last,
    );

    return (
      from: from,
      to: (toChapter.fieldValue.asTypedWholeNumber ?? last).clamp(from, last),
    );
  }

  ReadingFormController()
    : super(
        debugName: 'reading',
        validationMode: ValidationMode.onUserInteraction,
      ) {
    registerFields([book, fromChapter, toChapter, perDay]);
    fromChapter.subscribeToFields([toChapter, book]);
    toChapter.subscribeToFields([fromChapter, book]);
  }

  void pickBook(BibleBook picked) {
    book.setValue(picked);
    showChapters(from: 1, to: picked.chapters);
  }

  void showChapters({required int from, required int to}) {
    fromChapter.setValue(from.inArabicDigits);
    toChapter.setValue(to.inArabicDigits);
  }

  void stepPerDay(int by) => perDay.setValue(
    (perDay.fieldValue + by).clamp(1, ReadingSpec.maxChaptersPerDay),
  );

  NewReadingItem? validatedReading() => switch ((book.fieldValue, typedRange)) {
    (final picked?, final range?) => NewReadingItem(
      book: picked,
      fromChapter: range.from,
      toChapter: range.to,
      chaptersPerDay: perDay.fieldValue,
    ),
    _ => null,
  };

  ReadingRangeError? _errorOf(
    String own, {
    required String from,
    required String to,
  }) {
    final last = book.fieldValue?.chapters;
    if (last == null) return null;
    if (!_isChapter(own, last)) return ReadingRangeError.outsideBook;
    if (!_isChapter(from, last) || !_isChapter(to, last)) return null;

    return (from.asTypedWholeNumber ?? 0) > (to.asTypedWholeNumber ?? 0)
        ? ReadingRangeError.startAfterEnd
        : null;
  }

  bool _isChapter(String typed, int last) => switch (typed.asTypedWholeNumber) {
    final number? => number >= 1 && number <= last,
    null => false,
  };
}
