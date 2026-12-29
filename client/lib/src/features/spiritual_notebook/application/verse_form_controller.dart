import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';

/// A verse picked by its book, then its chapter and number.
class VerseFormController extends AdvancedFormController {
  final book = AdvancedFieldController<BibleBook?, VerseNumberError>(
    initialValue: null,
  );
  late final AdvancedTextFieldController<VerseNumberError> chapter =
      AdvancedTextFieldController(
        validator: (typed) =>
            _errorOf(typed, last: book.fieldValue?.chapters ?? 0),
      );
  late final AdvancedTextFieldController<VerseNumberError> verse =
      AdvancedTextFieldController(
        validator: (typed) => _errorOf(typed, last: AnswerVerse.maxVerse),
      );

  VerseFormController()
    : super(
        debugName: 'verse',
        validationMode: ValidationMode.onUserInteraction,
      ) {
    registerFields([book, chapter, verse]);
    chapter.subscribeToFields([book]);
  }

  Future<AnswerVerse?> validatedVerse() async {
    if (!await validate()) return null;

    return switch ((
      book.fieldValue,
      chapter.fieldValue.asTypedWholeNumber,
      verse.fieldValue.asTypedWholeNumber,
    )) {
      (final picked?, final chapterNumber?, final verseNumber?) => AnswerVerse(
        book: picked.code,
        bookName: picked.name,
        chapter: chapterNumber,
        verse: verseNumber,
      ),
      _ => null,
    };
  }

  VerseNumberError? _errorOf(String typed, {required int last}) =>
      switch (typed.asTypedWholeNumber) {
        final number? when number >= 1 && number <= last => null,
        _ => VerseNumberError.outOfRange,
      };
}
