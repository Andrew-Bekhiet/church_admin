import 'package:church_admin/src/features/spiritual_notebook/application/reading_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_range_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const acts = BibleBook(
    code: 'ACT',
    name: 'أعمال الرسل',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );
  const jude = BibleBook(
    code: 'JUD',
    name: 'يهوذا',
    chapters: 1,
    testament: BibleTestament.newTestament,
  );

  const genesis = BibleBook(
    code: 'GEN',
    name: 'التكوين',
    chapters: 50,
    testament: BibleTestament.oldTestament,
  );

  ReadingFormController formOnActs() {
    final form = ReadingFormController();
    addTearDown(form.dispose);
    form.pickBook(acts);

    return form;
  }

  group('ReadingFormController', () {
    test('a picked book is read whole, a chapter a day', () {
      final form = formOnActs();

      expect(
        form.reading,
        const NewReadingItem(
          book: acts,
          fromChapter: 1,
          toChapter: 28,
          chaptersPerDay: 1,
        ),
      );
    });

    test('another book is read from its own first chapter to its last', () {
      final form = formOnActs()
        ..setChapters(from: 9, to: 12)
        ..pickBook(jude);

      expect(form.validRange, (from: 1, to: 1));
    });

    test('a book picked after a wrong range is shown and read whole', () {
      final form = formOnActs();
      form.toChapter.setValue('٥');
      form.toChapter.setValue('٥٠');
      form.book.setValue(null);

      form.pickBook(genesis);

      expect(
        (form.validRange, form.sliderRange, form.reading?.toChapter),
        ((from: 1, to: 50), (from: 1, to: 50), 50),
      );
    });

    test('chapters slid to are written in the two fields', () {
      final form = formOnActs()..setChapters(from: 3, to: 12);

      expect(
        (form.fromChapter.fieldValue, form.toChapter.fieldValue),
        ('٣', '١٢'),
      );
    });

    test('a range outside the book is no valid form', () async {
      final form = formOnActs();

      form.toChapter.setValue('99');

      expect(await form.validate(), isFalse);
      expect(form.toChapter.error, ReadingRangeError.outsideBook);
      expect((form.validRange, form.reading), (null, null));
    });

    test('the slider of a wrong range stays inside the book', () {
      final form = formOnActs();

      form.toChapter.setValue('99');

      expect(form.sliderRange, (from: 1, to: 28));
    });

    test('a start after the end says so on both fields', () {
      final form = formOnActs()..setChapters(from: 3, to: 12);

      form.fromChapter.setValue('20');

      expect(
        (form.fromChapter.error, form.toChapter.error, form.rangeError),
        (
          ReadingRangeError.startAfterEnd,
          ReadingRangeError.startAfterEnd,
          ReadingRangeError.startAfterEnd,
        ),
      );
    });

    test('a later end clears the error of the start', () {
      final form = formOnActs()..setChapters(from: 3, to: 12);
      form.fromChapter.setValue('20');

      form.toChapter.setValue('25');

      expect((form.fromChapter.error, form.rangeError), (null, null));
    });

    test('an earlier start clears the error of the end', () {
      final form = formOnActs()..setChapters(from: 9, to: 5);

      form.fromChapter.setValue('2');

      expect((form.toChapter.error, form.rangeError), (null, null));
    });

    test('there is no reading before a book is picked', () {
      final form = ReadingFormController();
      addTearDown(form.dispose);

      expect(form.reading, isNull);
    });

    test('chapters a day stay from one to the most the Core takes', () {
      final form = formOnActs()..stepPerDay(-1);

      final least = form.perDay.fieldValue;
      for (int step = 0; step < 20; step++) {
        form.stepPerDay(1);
      }

      expect((least, form.perDay.fieldValue), (1, 10));
    });
  });
}
