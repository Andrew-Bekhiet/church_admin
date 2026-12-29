import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/dated_verses_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_verses_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_verses_in_words.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 27);

  SplitVerses split(int perDay, {String? lastDay}) => SplitVerses(
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    perDay: perDay,
    lastDay: lastDay,
  );

  DatedPassage passage(String date, {int chapter = 5}) => DatedPassage(
    date: date,
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: chapter,
    fromVerse: 1,
    toVerse: 4,
  );

  setUpAll(() => initializeDateFormatting('ar_EG'));

  group('What a rule says under verses cut into days', () {
    for (final (perDay, words) in const [
      (1, 'آية في اليوم'),
      (2, 'آيتين في اليوم'),
      (3, '٣ آيات في اليوم'),
      (10, '١٠ آيات في اليوم'),
      (11, '١١ آية في اليوم'),
      (50, '٥٠ آية في اليوم'),
    ]) {
      test('$perDay a day reads $words', () {
        expect(split(perDay).detailFrom(today), words);
      });
    }

    test('it says the last day the Core gives', () {
      expect(
        split(4, lastDay: '2027-01-12').detailFrom(today),
        '٤ آيات في اليوم، لحد ١٢ يناير ٢٠٢٧',
      );
    });

    test('a last day in this year is said without its year', () {
      expect(
        split(4, lastDay: '2026-12-30').detailFrom(today),
        '٤ آيات في اليوم، لحد ٣٠ ديسمبر',
      );
    });

    test('a rule that ends first is said to end before the chapter does', () {
      expect(
        split(4, lastDay: '2027-01-12').detailFrom(
          today,
          endsOn: const CairoDay(year: 2027, month: 1, day: 10),
        ),
        '٤ آيات في اليوم، القانون هيخلص يوم ١٠ يناير ٢٠٢٧، '
        'قبل ما الإصحاح يخلص',
      );
    });

    test('a rule that ends on the last day still says that day', () {
      expect(
        split(4, lastDay: '2027-01-12').detailFrom(
          today,
          endsOn: const CairoDay(year: 2027, month: 1, day: 12),
        ),
        '٤ آيات في اليوم، لحد ١٢ يناير ٢٠٢٧',
      );
    });
  });

  group('What a rule says under verses chosen by day', () {
    test('it counts the dates and names the first one from today', () {
      final verses = DatedVerses(
        days: [
          passage('2027-01-03'),
          passage('2026-12-20'),
          passage('2026-12-29'),
        ],
      );

      expect(verses.detailFrom(today), '٣ أيام، الجاي ٢٩ ديسمبر');
    });

    test('today is still to come', () {
      final verses = DatedVerses(days: [passage('2026-12-27')]);

      expect(verses.detailFrom(today), 'يوم واحد، الجاي ٢٧ ديسمبر');
    });

    test('after the last date it names no next one', () {
      final verses = DatedVerses(
        days: [passage('2026-12-20'), passage('2026-12-26')],
      );

      expect(verses.detailFrom(today), 'يومين، مفيش أيام جاية');
    });

    test('eleven dates and more are counted as one day each', () {
      final verses = DatedVerses(
        days: [
          for (int day = 1; day <= 11; day++)
            passage('2027-01-${'$day'.padLeft(2, '0')}'),
        ],
      );

      expect(verses.detailFrom(today), '١١ يوم، الجاي ١ يناير ٢٠٢٧');
    });

    test('with no date it says nothing', () {
      expect(const DatedVerses(days: []).detailFrom(today), isNull);
    });
  });

  test('a first day next year is asked for with its year', () {
    const window = DatedVersesWindow(
      first: CairoDay(year: 2027, month: 1, day: 3),
      last: CairoDay(year: 2099, month: 12, day: 31),
    );

    expect(
      withClock(
        Clock.fixed(DateTime.utc(2026, 12, 27, 10)),
        () => DatedVersesError.beforeFirstDay.messageFor(window: window),
      ),
      'اختار من ٣ يناير ٢٠٢٧ أو بعده',
    );
  });

  test('a mode this version does not know says nothing under its title', () {
    expect(const UnknownVerses({'mode': 'x'}).detailFrom(today), isNull);
  });

  group("A day's verses", () {
    test('read from the first verse to the last', () {
      const verses = DayVerses(
        book: 'MAT',
        bookName: 'إنجيل متى',
        chapter: 5,
        fromVerse: 1,
        toVerse: 14,
      );

      expect(verses.passageIn(t), 'إنجيل متى ٥: ١ لـ ١٤');
    });

    test('of one verse name it once', () {
      const verses = DayVerses(
        book: 'MAT',
        bookName: 'إنجيل متى',
        chapter: 5,
        fromVerse: 3,
        toVerse: 3,
      );

      expect(verses.passageIn(t), 'إنجيل متى ٥: ٣');
    });

    DayItem item({String? title}) => DayItem(
      key: 'v_0a0b0c0d',
      type: CoreItemType.check,
      target: 1,
      value: 0,
      core: false,
      title: title,
      verses: const DayVerses(
        book: 'MAT',
        bookName: 'إنجيل متى',
        chapter: 5,
        fromVerse: 1,
        toVerse: 4,
      ),
    );

    test("name their item by the Core's title", () {
      expect(item(title: 'آيات النهارده').nameIn(t), 'آيات النهارده');
    });

    test('name an item that has no title', () {
      expect(
        (item().nameIn(t), item().shortNameIn(t)),
        ('إنجيل متى ٥: ١ لـ ٤', 'إنجيل متى ٥: ١ لـ ٤'),
      );
    });
  });

  group('A verses item in a rule', () {
    RuleItem item(RuleVerses verses, {required String title}) => RuleItem(
      key: 'v_0a0b0c0d',
      type: CoreItemType.check,
      target: 1,
      core: false,
      title: title,
      verses: verses,
    );

    test('is named by its verses, not by the pace in its title', () {
      final held = item(split(4), title: 'إنجيل متى ٥، ٤ آيات في اليوم');

      expect(
        (held.nameInRuleIn(t), held.tileNameIn(t)),
        ('إنجيل متى ٥', 'إنجيل متى ٥'),
      );
    });

    test('by day is named by its earliest verses, not by «آيات»', () {
      final held = item(
        DatedVerses(
          days: [
            passage('2026-12-29', chapter: 6),
            passage('2026-12-28'),
          ],
        ),
        title: 'آيات',
      );

      expect(held.nameInRuleIn(t), 'إنجيل متى ٥');
    });

    test('in a mode this version does not know keeps its title', () {
      final held = item(
        const UnknownVerses({'mode': 'x'}),
        title: 'آيات الأسبوع',
      );

      expect(
        (held.nameInRuleIn(t), held.tileNameIn(t)),
        ('آيات الأسبوع', 'آيات الأسبوع'),
      );
    });
  });
}
