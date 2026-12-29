import 'package:church_admin/src/features/spiritual_notebook/application/split_verses_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_verses_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const matthew = BibleBook(
    code: 'MAT',
    name: 'إنجيل متى',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );
  const startsOn = '2026-12-27';
  const everyDay = {
    CoreWeekday.sunday,
    CoreWeekday.monday,
    CoreWeekday.tuesday,
    CoreWeekday.wednesday,
    CoreWeekday.thursday,
    CoreWeekday.friday,
    CoreWeekday.saturday,
  };

  late SplitVersesFormController form;

  SplitVersesFormController open({HeldSplit? held, bool isOwn = false}) =>
      SplitVersesFormController(held: held, isOwn: isOwn);

  void fill({String chapter = '5', String perDay = '4', String message = ''}) {
    form.book.setValue(matthew);
    form.chapter.setValue(chapter);
    form.perDay.setValue(perDay);
    form.message.setValue(message);
  }

  setUp(() => form = open());
  tearDown(() => form.dispose());

  group('SplitVersesFormController', () {
    test('a filled form is the split on every day, without a start', () async {
      fill();

      expect(
        await form.validatedVerses(),
        const NewVersesItem(
          SplitVerses(
            book: 'MAT',
            bookName: 'إنجيل متى',
            chapter: 5,
            perDay: 4,
          ),
          chosenDays: everyDay,
        ),
      );
    });

    test('takes Arabic and Persian digits', () async {
      fill(chapter: '١٢', perDay: '۵۰');

      final verses = (await form.validatedVerses())?.verses;

      expect(verses, isA<SplitVerses>());
      expect((verses! as SplitVerses).chapter, 12);
      expect((verses as SplitVerses).perDay, 50);
    });

    for (final (chapter, perDay) in [
      ('', '4'),
      ('0', '4'),
      ('29', '4'),
      ('x', '4'),
      ('5', ''),
      ('5', '0'),
      ('5', '51'),
      ('5', '1.5'),
    ]) {
      test('chapter "$chapter" with "$perDay" a day is refused', () async {
        fill(chapter: chapter, perDay: perDay);

        expect(await form.validatedVerses(), isNull);
        expect(form.choiceFrom(startsOn), isNull);
      });
    }

    test('with no day it is refused', () async {
      fill();
      form.days.setValue(const {});

      expect(await form.validatedVerses(), isNull);
      expect(form.days.error, SplitVersesError.noDay);
      expect(form.choiceFrom(startsOn), isNull);
    });

    test('with no book there is nothing to ask', () {
      form.chapter.setValue('5');
      form.perDay.setValue('4');

      expect(form.choiceFrom(startsOn), isNull);
    });

    test('asks for the chapter from the start on the days chosen', () {
      fill();
      form.days.setValue(const {CoreWeekday.wednesday, CoreWeekday.sunday});

      expect(
        form.choiceFrom(startsOn),
        const SplitChoice(
          book: 'MAT',
          chapter: 5,
          perDay: 4,
          startDate: startsOn,
          weekdays: {CoreWeekday.sunday, CoreWeekday.wednesday},
        ),
      );
    });

    test('a message is trimmed and the hour is kept', () async {
      fill(message: '  اقرأها بهدوء  ');
      form.remindAt.setValue('07:00');

      final verses = (await form.validatedVerses())?.verses;

      expect((verses! as SplitVerses).message, 'اقرأها بهدوء');
      expect((verses as SplitVerses).remindAt, '07:00');
    });

    test('a blank message is none', () async {
      fill(message: '   ');

      final verses = (await form.validatedVerses())?.verses;

      expect((verses! as SplitVerses).message, isNull);
    });

    test('a message of 200 emoji is taken, one more is not', () async {
      fill(message: '🙏' * 200);
      expect(await form.validatedVerses(), isNotNull);

      form.message.setValue('🙏' * 201);
      expect(await form.validatedVerses(), isNull);
      expect(form.message.error, SplitVersesError.messageTooLong);
    });

    test('a message with a control character is refused', () async {
      fill(message: 'اقرأ\u0007');

      expect(await form.validatedVerses(), isNull);
      expect(form.message.error, SplitVersesError.messageUnreadable);
    });

    test('a message may have lines', () async {
      fill(message: 'اقرأ\r\nوصلي');

      final verses = (await form.validatedVerses())?.verses;

      expect((verses! as SplitVerses).message, 'اقرأ\nوصلي');
    });

    test('his own split carries no message', () async {
      form.dispose();
      form = open(isOwn: true);
      fill(message: 'لنفسي');

      final verses = (await form.validatedVerses())?.verses;

      expect((verses! as SplitVerses).message, isNull);
    });

    group('over a held split', () {
      const HeldSplit held = (
        split: SplitVerses(
          book: 'MAT',
          chapter: 5,
          perDay: 4,
          startDate: '2026-11-01',
          message: 'رسالة',
          remindAt: '20:00',
        ),
        book: matthew,
        days: {CoreWeekday.monday},
      );

      setUp(() {
        form.dispose();
        form = open(held: held);
      });

      test('shows what it holds and keeps its start', () async {
        expect(form.chapter.fieldValue, '٥');
        expect(form.perDay.fieldValue, '٤');
        expect(form.message.fieldValue, 'رسالة');
        expect(form.remindAt.fieldValue, '20:00');
        expect(form.choiceFrom(startsOn)?.startDate, '2026-11-01');

        final edit = await form.validatedVerses();

        expect(edit?.days, {CoreWeekday.monday});
        expect((edit!.verses as SplitVerses).startDate, '2026-11-01');
      });

      test('another chapter has no start of its own', () async {
        form.chapter.setValue('6');

        expect(form.choiceFrom(startsOn)?.startDate, startsOn);
        final edit = await form.validatedVerses();
        expect((edit!.verses as SplitVerses).startDate, isNull);
      });
    });
  });
}
