import 'package:church_admin/src/features/spiritual_notebook/application/dated_passage_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/dated_verses_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/split_verses_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const matthew = BibleBook(
    code: 'MAT',
    name: 'إنجيل متى',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );
  const split = SplitVerses(
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    perDay: 4,
    startDate: '2026-12-13',
    message: 'اقرأها بهدوء',
    remindAt: '07:00',
    lastDay: '2027-01-06',
  );
  const past = DatedPassage(
    date: '2026-12-20',
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    fromVerse: 1,
    toVerse: 2,
    message: 'أول يوم',
  );
  const coming = DatedPassage(
    date: '2026-12-30',
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 6,
    fromVerse: 1,
    toVerse: 3,
  );
  const window = DatedVersesWindow(
    first: CairoDay(year: 2026, month: 12, day: 26),
    last: CairoDay(year: 2027, month: 1, day: 31),
  );

  RuleItemByDay held(
    RuleVerses verses, {
    Set<CoreWeekday> days = const {CoreWeekday.sunday, CoreWeekday.wednesday},
  }) => RuleItemByDay({
    for (final day in days)
      day: RuleItem(
        key: 'v_0a0b0c0d',
        type: CoreItemType.check,
        target: 1,
        core: false,
        verses: verses,
      ),
  });

  SplitVersesFormController formOn(
    SplitVerses verses, {
    SplitVerses? saved,
    bool isNeverSaved = false,
  }) {
    final form = SplitVersesFormController(
      held: (
        split: verses,
        book: matthew,
        days: {CoreWeekday.sunday, CoreWeekday.wednesday},
      ),
      saved: isNeverSaved ? null : held(saved ?? verses),
    );
    addTearDown(form.dispose);

    return form;
  }

  group('a held split', () {
    test('opened and left writes what was held, on its days', () async {
      final form = formOn(split);

      final edit = await form.validatedVerses();

      expect(edit?.verses.toWriteJson(), {
        'mode': 'split',
        'book': 'MAT',
        'chapter': 5,
        'per_day': 4,
        'start_date': '2026-12-13',
        'message': 'اقرأها بهدوء',
        'remind_at': '07:00',
      });
      expect(edit?.days, {CoreWeekday.sunday, CoreWeekday.wednesday});
      expect(form.value.wasModified, isFalse);
      expect(form.recountedFrom, isNull);
    });

    test('with another number of verses is counted again from its start', () {
      final form = formOn(split)..perDay.setValue('٦');

      expect(
        form.recountedFrom,
        const CairoDay(year: 2026, month: 12, day: 13),
      );
      expect(form.choiceFrom('2026-12-27')?.startDate, '2026-12-13');
    });

    test('with other days is counted again, until they are put back', () {
      final form = formOn(split)..days.setValue({CoreWeekday.sunday});

      expect(form.recountedFrom, isNotNull);

      form.days.setValue({CoreWeekday.wednesday, CoreWeekday.sunday});

      expect(form.recountedFrom, isNull);
    });

    test('moved to another chapter starts anew', () async {
      final form = formOn(split)
        ..chapter.setValue('٦')
        ..perDay.setValue('٦');

      final edit = await form.validatedVerses();

      expect(edit?.verses, isA<SplitVerses>());
      expect((edit?.verses as SplitVerses?)?.startDate, isNull);
      expect(form.recountedFrom, isNull);
    });

    test('put back on the chapter the Core holds keeps its start', () async {
      final form = formOn(
        const SplitVerses(book: 'MAT', chapter: 6, perDay: 4),
        saved: split,
      )..chapter.setValue('٥');

      final edit = await form.validatedVerses();

      expect((edit?.verses as SplitVerses?)?.startDate, '2026-12-13');
      expect(form.choiceFrom('2026-12-27')?.startDate, '2026-12-13');
    });

    test('never saved says nothing of counting again', () {
      final form = formOn(
        const SplitVerses(book: 'MAT', chapter: 5, perDay: 4),
        isNeverSaved: true,
      )..perDay.setValue('٦');

      expect(form.recountedFrom, isNull);
    });
  });

  group('held dates', () {
    test(
      'fill the list, with their hour, and are written as they were',
      () async {
        final form = DatedVersesFormController(
          held: const DatedVerses(days: [coming, past], remindAt: '18:00'),
        );
        addTearDown(form.dispose);

        expect(form.passages.fieldValue, [past, coming]);
        expect(form.remindAt.fieldValue, '18:00');

        final edit = await form.validatedVerses();

        expect(
          edit?.verses,
          const DatedVerses(
            days: [past, coming],
            remindAt: '18:00',
          ),
        );
        expect(edit?.days, {CoreWeekday.sunday, CoreWeekday.wednesday});
        expect(form.value.wasModified, isFalse);
      },
    );

    DatedPassageFormController passageForm({
      DatedPassage? editing,
      Set<String> takenDates = const {},
    }) {
      final form = DatedPassageFormController(
        window: window,
        readCounts: () => const [],
        editing: editing,
        editingBook: matthew,
        takenDates: takenDates,
      );
      addTearDown(form.dispose);

      return form;
    }

    test(
      'one already past is kept as it is when its verses are edited',
      () async {
        final form = passageForm(editing: past)..toVerse.setValue('٤');

        final passage = await form.validatedPassage();

        expect(passage?.date, '2026-12-20');
        expect(passage?.toVerse, 4);
      },
    );

    test('one already past cannot move to another past date', () async {
      final form = passageForm(editing: past)
        ..date.setValue(const CairoDay(year: 2026, month: 12, day: 21));

      expect(await form.validatedPassage(), isNull);
      expect(form.date.error, DatedVersesError.beforeFirstDay);
    });

    test('a new one cannot be put on a past date', () async {
      final form = passageForm()
        ..date.setValue(const CairoDay(year: 2026, month: 12, day: 20));

      expect(await form.validatedPassage(), isNull);
      expect(form.date.error, DatedVersesError.beforeFirstDay);
    });
  });
}
