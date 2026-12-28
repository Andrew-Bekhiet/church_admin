import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

typedef HeldSplit = ({
  SplitVerses split,
  BibleBook? book,
  Set<CoreWeekday> days,
});

class SplitVersesFormController extends AdvancedFormController {
  final HeldSplit? _held;
  final RuleItemByDay? _saved;

  final bool isOwn;

  late final AdvancedFieldController<BibleBook?, SplitVersesError> book =
      AdvancedFieldController(initialValue: _held?.book);

  late final AdvancedTextFieldController<SplitVersesError> chapter =
      AdvancedTextFieldController(
        initialValue: _held?.split.chapter.inArabicDigits ?? '',
        validator: (typed) =>
            _chapterIn(typed) == null ? SplitVersesError.chapterOutside : null,
      );

  late final AdvancedTextFieldController<SplitVersesError> perDay =
      AdvancedTextFieldController(
        initialValue: _held?.split.perDay.inArabicDigits ?? '',
        validator: (typed) =>
            _perDayIn(typed) == null ? SplitVersesError.perDayOutside : null,
      );

  late final AdvancedMultiSelectFieldController<CoreWeekday, SplitVersesError>
  days = AdvancedMultiSelectFieldController(
    initialValue: _held?.days ?? WeekdaySet.everyDay.days,
    options: [...WeekdaySet.everyDay.days],
    validator: (days) => days.isEmpty ? SplitVersesError.noDay : null,
  );

  late final AdvancedTextFieldController<SplitVersesError> message =
      AdvancedTextFieldController(
        initialValue: _held?.split.message ?? '',
        validator: _validateMessage,
      );

  late final AdvancedFieldController<String?, SplitVersesError> remindAt =
      AdvancedFieldController(initialValue: _held?.split.remindAt);

  CairoDay? get recountedFrom {
    final saved = _saved;
    final split = saved?.whole.verses;
    if (saved == null || split is! SplitVerses) return null;
    final isSameChapter =
        split.book == book.fieldValue?.code &&
        split.chapter == _chapterIn(chapter.fieldValue);
    final isOtherPace = switch (_perDayIn(perDay.fieldValue)) {
      final pace? => pace != split.perDay,
      null => false,
    };
    final isOtherDays =
        days.fieldValue.isNotEmpty &&
        !const SetEquality<CoreWeekday>().equals(saved.days, days.fieldValue);

    return isSameChapter && (isOtherPace || isOtherDays)
        ? CairoDay.tryParseWire(split.startDate)
        : null;
  }

  String? get writtenMessage => switch (message.fieldValue.asCoreKeeps) {
    final written when written.isNotEmpty && !isOwn => written,
    _ => null,
  };

  SplitVersesFormController({this.isOwn = false, this._held, this._saved})
    : super(
        debugName: 'split verses',
        validationMode: ValidationMode.onUserInteraction,
      ) {
    registerFields([book, chapter, perDay, days, message, remindAt]);
    chapter.subscribeToFields([book]);
  }

  SplitChoice? choiceFrom(String startsOn) => switch ((
    book.fieldValue,
    _chapterIn(chapter.fieldValue),
    _perDayIn(perDay.fieldValue),
  )) {
    (final picked?, final chapterNumber?, final pace?)
        when days.fieldValue.isNotEmpty =>
      SplitChoice(
        book: picked.code,
        chapter: chapterNumber,
        perDay: pace,
        startDate: _keptStart(picked, chapterNumber) ?? startsOn,
        weekdays: {...days.fieldValue},
      ),
    _ => null,
  };

  Future<NewVersesItem?> validatedVerses() async {
    if (!await validate()) return null;

    return switch ((
      book.fieldValue,
      _chapterIn(chapter.fieldValue),
      _perDayIn(perDay.fieldValue),
    )) {
      (final picked?, final chapterNumber?, final pace?) => NewVersesItem(
        SplitVerses(
          book: picked.code,
          bookName: picked.name,
          chapter: chapterNumber,
          perDay: pace,
          startDate: _keptStart(picked, chapterNumber),
          message: writtenMessage,
          remindAt: remindAt.fieldValue,
        ),
        chosenDays: {...days.fieldValue},
      ),
      _ => null,
    };
  }

  String? _keptStart(BibleBook picked, int chapterNumber) =>
      [_held?.split, _saved?.whole.verses]
          .whereType<SplitVerses>()
          .where(
            (split) =>
                split.book == picked.code && split.chapter == chapterNumber,
          )
          .map((split) => split.startDate)
          .nonNulls
          .firstOrNull;

  int? _chapterIn(String typed) =>
      _wholeWithin(typed, book.fieldValue?.chapters ?? 0);

  int? _perDayIn(String typed) =>
      _wholeWithin(typed, SplitVersesError.maxPerDay);

  int? _wholeWithin(String typed, int last) =>
      switch (typed.asTypedWholeNumber) {
        final number? when number >= 1 && number <= last => number,
        _ => null,
      };

  SplitVersesError? _validateMessage(String typed) => switch (typed) {
    _ when isOwn => null,
    _ when typed.coreLength > SplitVersesError.maxMessageLength =>
      SplitVersesError.messageTooLong,
    _ when !typed.isPlainText => SplitVersesError.messageUnreadable,
    _ => null,
  };
}
