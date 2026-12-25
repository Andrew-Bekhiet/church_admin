import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';

class ReadingFormController extends AdvancedFormController {
  final book = AdvancedFieldController<BibleBook?, ReadingRangeError>(
    initialValue: null,
  );
  final fromChapter = AdvancedTextFieldController<ReadingRangeError>();
  final toChapter = AdvancedTextFieldController<ReadingRangeError>();
  final perDay = AdvancedFieldController<int, ReadingRangeError>(
    initialValue: 1,
  );

  ({int from, int to}) _lastTypedRange = (from: 1, to: 1);

  ({int from, int to}) get chapters => _lastTypedRange;

  ReadingRangeError? get rangeError =>
      book.fieldValue != null && _typedRange == null
      ? ReadingRangeError.outsideBook
      : null;

  ({int from, int to})? get _typedRange {
    final from = fromChapter.fieldValue.asTypedWholeNumber;
    final to = toChapter.fieldValue.asTypedWholeNumber;
    final last = book.fieldValue?.chapters;
    if (from == null || to == null || last == null) return null;

    return from >= 1 && from <= to && to <= last ? (from: from, to: to) : null;
  }

  ReadingFormController() : super(debugName: 'reading') {
    registerFields([book, fromChapter, toChapter, perDay]);
    fromChapter.addListener(_keepTypedRange);
    toChapter.addListener(_keepTypedRange);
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

  NewReadingItem? validatedReading() =>
      switch ((book.fieldValue, _typedRange)) {
        (final picked?, final range?) => NewReadingItem(
          book: picked,
          fromChapter: range.from,
          toChapter: range.to,
          chaptersPerDay: perDay.fieldValue,
        ),
        _ => null,
      };

  void _keepTypedRange() => _lastTypedRange = _typedRange ?? _lastTypedRange;
}
