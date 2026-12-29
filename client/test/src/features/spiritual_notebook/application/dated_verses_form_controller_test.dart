import 'package:church_admin/src/features/spiritual_notebook/application/dated_passage_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/dated_verses_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/book_verse_counts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const matthew = BibleBook(
    code: 'MAT',
    name: 'إنجيل متى',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );
  const counts = [
    BookVerseCounts(code: 'MAT', verseCounts: [25, 23, 17, 25, 48]),
  ];
  const window = DatedVersesWindow(
    first: CairoDay(year: 2026, month: 12, day: 27),
    last: CairoDay(year: 2027, month: 1, day: 31),
  );
  const sunday = DatedPassage(
    date: '2026-12-27',
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    fromVerse: 1,
    toVerse: 4,
  );
  const monday = DatedPassage(
    date: '2026-12-28',
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    fromVerse: 5,
    toVerse: 9,
  );

  group('DatedVersesWindow', () {
    const today = CairoDay(year: 2026, month: 12, day: 26);

    test('starts on the day a later rule starts', () {
      expect(
        DatedVersesWindow.of(
          today: today,
          startsOn: const CairoDay(year: 2027, month: 1, day: 10),
        ).first,
        const CairoDay(year: 2027, month: 1, day: 10),
      );
    });

    test('starts today for a rule already running', () {
      expect(
        DatedVersesWindow.of(
          today: today,
          startsOn: const CairoDay(year: 2026, month: 11, day: 1),
        ).first,
        today,
      );
    });

    test('ends on the last day of the rule', () {
      expect(
        DatedVersesWindow.of(
          today: today,
          startsOn: today,
          endsOn: const CairoDay(year: 2027, month: 2, day: 1),
        ).last,
        const CairoDay(year: 2027, month: 2, day: 1),
      );
    });

    test('runs to the last day of 2099 when the rule has no end', () {
      expect(
        DatedVersesWindow.of(today: today, startsOn: today).last,
        const CairoDay(year: 2099, month: 12, day: 31),
      );
    });

    test('never passes the last day of 2099', () {
      expect(
        DatedVersesWindow.of(
          today: today,
          startsOn: today,
          endsOn: const CairoDay(year: 2100, month: 1, day: 1),
        ).last,
        const CairoDay(year: 2099, month: 12, day: 31),
      );
    });
  });

  group('DatedPassageFormController', () {
    late DatedPassageFormController form;

    DatedPassageFormController open({
      Set<String> takenDates = const {},
      DatedPassage? editing,
      bool isOwn = false,
    }) => DatedPassageFormController(
      window: window,
      takenDates: takenDates,
      editing: editing,
      editingBook: editing == null ? null : matthew,
      isOwn: isOwn,
      readCounts: () => counts,
    );

    void fill({
      CairoDay? date = const CairoDay(year: 2026, month: 12, day: 27),
      String chapter = '5',
      String from = '1',
      String to = '4',
      String message = '',
    }) {
      form.date.setValue(date);
      form.book.setValue(matthew);
      form.chapter.setValue(chapter);
      form.fromVerse.setValue(from);
      form.toVerse.setValue(to);
      form.message.setValue(message);
    }

    setUp(() => form = open());
    tearDown(() => form.dispose());

    test('a filled form is the passage of its date', () async {
      fill();

      expect(await form.validatedPassage(), sunday);
    });

    test('takes Arabic and Persian digits', () async {
      fill(chapter: '٥', from: '۱', to: '٤');

      expect(await form.validatedPassage(), sunday);
    });

    test('keeps the message', () async {
      fill(message: ' اقرأها بهدوء ');

      expect((await form.validatedPassage())?.message, 'اقرأها بهدوء');
    });

    test('his own passage has no message', () async {
      form.dispose();
      form = open(isOwn: true);
      fill(message: 'ليا أنا');

      expect((await form.validatedPassage())?.message, isNull);
    });

    for (final (name, date, error) in [
      ('no date', null, DatedVersesError.noDate),
      (
        'a date before the first day',
        const CairoDay(year: 2026, month: 12, day: 26),
        DatedVersesError.beforeFirstDay,
      ),
      (
        'a date after the last day',
        const CairoDay(year: 2027, month: 2, day: 1),
        DatedVersesError.afterLastDay,
      ),
    ]) {
      test('refuses $name', () async {
        fill(date: date);

        expect(await form.validatedPassage(), isNull);
        expect(form.date.error, error);
      });
    }

    test('refuses a date already chosen', () async {
      form.dispose();
      form = open(takenDates: {'2026-12-27'});
      fill();

      expect(await form.validatedPassage(), isNull);
      expect(form.date.error, DatedVersesError.dateTaken);
    });

    test('an edited passage keeps its message', () async {
      form.dispose();
      form = open(editing: sunday.copyWith(message: 'اقرأها بهدوء'));
      form.toVerse.setValue('9');

      expect((await form.validatedPassage())?.message, 'اقرأها بهدوء');
    });

    test('an edited passage keeps its own date', () async {
      form.dispose();
      form = open(takenDates: {'2026-12-28'}, editing: sunday);

      expect(await form.validatedPassage(), sunday);
    });

    test('a chapter outside the book is refused', () async {
      fill(chapter: '29');

      expect(await form.validatedPassage(), isNull);
      expect(form.chapter.error, DatedVersesError.chapterOutside);
    });

    for (final (name, from) in [('zero', '0'), ('past the chapter', '49')]) {
      test('a first verse that is $name is refused', () async {
        fill(from: from, to: '48');

        expect(await form.validatedPassage(), isNull);
        expect(form.fromVerse.error, DatedVersesError.verseOutside);
      });
    }

    test('a last verse past the chapter is refused', () async {
      fill(to: '49');

      expect(await form.validatedPassage(), isNull);
      expect(form.toVerse.error, DatedVersesError.verseOutside);
    });

    test('the last verse of the chapter is taken', () async {
      fill(from: '48', to: '48');

      expect((await form.validatedPassage())?.toVerse, 48);
    });

    test('a last verse before the first is refused', () async {
      fill(from: '6', to: '5');

      expect(await form.validatedPassage(), isNull);
      expect(form.toVerse.error, DatedVersesError.toBeforeFrom);
    });

    test('a message of 200 characters is taken and of 201 is not', () async {
      fill(message: 'ا' * 200);
      expect(await form.validatedPassage(), isNotNull);

      fill(message: 'ا' * 201);
      expect(await form.validatedPassage(), isNull);
      expect(form.message.error, DatedVersesError.messageTooLong);
    });

    test('a message the Core cannot keep is refused', () async {
      fill(message: 'ا\u0007');

      expect(await form.validatedPassage(), isNull);
      expect(form.message.error, DatedVersesError.messageUnreadable);
    });
  });

  group('DatedVersesFormController', () {
    late DatedVersesFormController form;

    setUp(() => form = DatedVersesFormController());
    tearDown(() => form.dispose());

    test('keeps the dates in date order', () {
      form
        ..put(monday)
        ..put(sunday);

      expect(form.passages.fieldValue, [sunday, monday]);
    });

    test('an edited date replaces the one it was', () {
      final moved = sunday.copyWith(date: '2026-12-29');
      form
        ..put(sunday)
        ..put(monday)
        ..put(moved, replacing: sunday);

      expect(form.passages.fieldValue, [monday, moved]);
    });

    test('a removed date is gone', () {
      form
        ..put(sunday)
        ..put(monday)
        ..remove(sunday);

      expect(form.passages.fieldValue, [monday]);
    });

    test('the dates taken for an edit leave out its own', () {
      form
        ..put(sunday)
        ..put(monday);

      expect(form.takenDates(except: sunday), {'2026-12-28'});
      expect(form.takenDates(), {'2026-12-27', '2026-12-28'});
    });

    test('is full at 31 dates and takes no more', () {
      for (int day = 1; day <= 30; day++) {
        form.put(sunday.copyWith(date: '2027-01-${'$day'.padLeft(2, '0')}'));
      }
      expect(form.isFull, isFalse);
      form
        ..put(sunday)
        ..put(monday);

      expect(form.isFull, isTrue);
      expect(form.passages.fieldValue, hasLength(31));
      expect(form.takenDates(), isNot(contains('2026-12-28')));
    });

    test('an empty list is not added, and says why', () async {
      expect(await form.validatedVerses(), isNull);
      expect(form.passages.error, DatedVersesError.noDates);
    });

    test('is the verses by day on the weekdays of their dates', () async {
      form
        ..put(monday)
        ..put(sunday)
        ..remindAt.setValue('07:00');

      expect(
        await form.validatedVerses(),
        const NewVersesItem(
          DatedVerses(days: [sunday, monday], remindAt: '07:00'),
          chosenDays: {CoreWeekday.sunday, CoreWeekday.monday},
        ),
      );
    });

    test('is not changed once its only date is removed', () {
      form
        ..put(sunday)
        ..remove(sunday);

      expect(form.value.wasModified, isFalse);
    });
  });
}
