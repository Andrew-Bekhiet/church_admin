import 'package:church_admin/church_admin.dart';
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
        form.validatedReading(),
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
        ..showChapters(from: 9, to: 12)
        ..pickBook(jude);

      expect(form.chapters, (from: 1, to: 1));
    });

    test('chapters slid to are written in the two fields', () {
      final form = formOnActs()..showChapters(from: 3, to: 12);

      expect(
        (form.fromChapter.fieldValue, form.toChapter.fieldValue),
        ('٣', '١٢'),
      );
    });

    test('a range outside the book gives no reading and says why', () {
      final form = formOnActs();

      form.toChapter.setValue('29');

      expect(form.validatedReading(), isNull);
      expect(form.rangeError, ReadingRangeError.outsideBook);
    });

    test('a range outside the book leaves the last chapters shown', () {
      final form = formOnActs()..showChapters(from: 3, to: 12);

      form.fromChapter.setValue('20');

      expect(form.chapters, (from: 3, to: 12));
    });

    test('there is no reading before a book is picked', () {
      final form = ReadingFormController();
      addTearDown(form.dispose);

      expect(form.validatedReading(), isNull);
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
