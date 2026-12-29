import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typed_whole_number.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/book_verse_counts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_message.dart';
import 'package:collection/collection.dart';

class DatedPassageFormController extends AdvancedFormController {
  static const int _anyVerse = 0x40000000;

  final DatedVersesWindow window;
  final Set<String> takenDates;
  final DatedPassage? editing;
  final BibleBook? _editingBook;
  final bool isOwn;
  final List<BookVerseCounts> Function() _readCounts;

  late final AdvancedFieldController<CairoDay?, DatedVersesError> date =
      AdvancedFieldController(
        initialValue: CairoDay.tryParseWire(editing?.date),
        validator: _validateDate,
      );

  late final AdvancedFieldController<BibleBook?, DatedVersesError> book =
      AdvancedFieldController(
        initialValue: _editingBook,
        validator: (book) => book == null ? DatedVersesError.noBook : null,
      );

  late final AdvancedTextFieldController<DatedVersesError> chapter =
      AdvancedTextFieldController(
        initialValue: editing?.chapter.inArabicDigits ?? '',
        validator: (typed) =>
            _chapterIn(typed) == null ? DatedVersesError.chapterOutside : null,
      );

  late final AdvancedTextFieldController<DatedVersesError> fromVerse =
      AdvancedTextFieldController(
        initialValue: editing?.fromVerse.inArabicDigits ?? '',
        validator: (typed) =>
            _verseIn(typed) == null ? DatedVersesError.verseOutside : null,
      );

  late final AdvancedTextFieldController<DatedVersesError> toVerse =
      AdvancedTextFieldController(
        initialValue: editing?.toVerse.inArabicDigits ?? '',
        validator: _validateToVerse,
      );

  late final AdvancedTextFieldController<DatedVersesError> message =
      AdvancedTextFieldController(
        initialValue: editing?.message ?? '',
        validator: _validateMessage,
      );

  int? get lastVerse => switch (_chapterIn(chapter.fieldValue)) {
    final number? =>
      _readCounts()
          .firstWhereOrNull((counts) => counts.code == book.fieldValue?.code)
          ?.verseCounts
          .elementAtOrNull(number - 1),
    null => null,
  };

  DatedPassageFormController({
    required this.window,
    required this._readCounts,
    this.takenDates = const {},
    this.isOwn = false,
    this.editing,
    this._editingBook,
  }) : super(
         debugName: 'dated passage',
         validationMode: ValidationMode.onUserInteraction,
       ) {
    registerFields([date, book, chapter, fromVerse, toVerse, message]);
    chapter.subscribeToFields([book]);
    fromVerse.subscribeToFields([chapter]);
    toVerse.subscribeToFields([chapter, fromVerse]);
  }

  Future<DatedPassage?> validatedPassage() async {
    if (!await validate()) return null;

    return switch ((
      date.fieldValue,
      book.fieldValue,
      _chapterIn(chapter.fieldValue),
      _verseIn(fromVerse.fieldValue),
      _verseIn(toVerse.fieldValue),
    )) {
      (final day?, final picked?, final number?, final from?, final to?) =>
        DatedPassage(
          date: day.wire,
          book: picked.code,
          bookName: picked.name,
          chapter: number,
          fromVerse: from,
          toVerse: to,
          message: VersesMessage(message.fieldValue, isOwn: isOwn).written,
        ),
      _ => null,
    };
  }

  DatedVersesError? _validateDate(CairoDay? day) => switch (day) {
    null => DatedVersesError.noDate,
    // A date already held may be past, as the Core takes it.
    _ when day.wire == editing?.date => null,
    _ when day.daysSince(window.first) < 0 => DatedVersesError.beforeFirstDay,
    _ when day.daysSince(window.last) > 0 => DatedVersesError.afterLastDay,
    _ when takenDates.contains(day.wire) => DatedVersesError.dateTaken,
    _ => null,
  };

  DatedVersesError? _validateToVerse(String typed) => switch ((
    _verseIn(typed),
    _verseIn(fromVerse.fieldValue),
  )) {
    (null, _) => DatedVersesError.verseOutside,
    (final to?, final from?) when to < from => DatedVersesError.toBeforeFrom,
    _ => null,
  };

  DatedVersesError? _validateMessage(String typed) =>
      switch (VersesMessage(typed, isOwn: isOwn)) {
        VersesMessage(isTooLong: true) => DatedVersesError.messageTooLong,
        VersesMessage(isUnreadable: true) => DatedVersesError.messageUnreadable,
        _ => null,
      };

  int? _chapterIn(String typed) =>
      typed.asTypedWholeNumberUpTo(book.fieldValue?.chapters ?? 0);

  int? _verseIn(String typed) =>
      typed.asTypedWholeNumberUpTo(lastVerse ?? _anyVerse);
}
