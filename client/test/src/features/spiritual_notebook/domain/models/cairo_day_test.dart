import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar_EG'));

  group('$CairoDay', () {
    test('is already the next day in Cairo late in the UTC evening', () {
      final day = CairoDay.of(DateTime.utc(2026, 12, 6, 22, 30));

      expect(day.wire, '2026-12-07');
    });

    test('takes Cairo summer time into account', () {
      final beforeMidnightInCairo = CairoDay.of(
        DateTime.utc(2026, 7, 15, 20, 30),
      );

      expect(beforeMidnightInCairo.wire, '2026-07-15');
    });

    test('is today in Cairo by the injected clock', () {
      final day = withClock(
        Clock.fixed(DateTime.utc(2026, 12, 6, 23)),
        CairoDay.today,
      );

      expect(day, CairoDay.of(DateTime.utc(2026, 12, 7, 12)));
    });

    test('numbers weekdays from Sunday as the Core does', () {
      final sunday = CairoDay.tryParseWire('2026-12-06');

      expect(sunday?.weekday, CoreWeekday.sunday);
    });

    test('crosses a month when adding days', () {
      final day = CairoDay.tryParseWire('2026-11-30')?.plusDays(1);

      expect(day?.wire, '2026-12-01');
    });

    test('reads nothing from a value that is not a day', () {
      expect(CairoDay.tryParseWire('not a day'), isNull);
    });
  });

  group('$CairoDay.nameFrom', () {
    const monday = CairoDay(year: 2026, month: 12, day: 7);

    test('calls today «النهارده»', () {
      expect(monday.nameIn(t, monday), 'النهارده');
    });

    test('calls the day before «امبارح»', () {
      expect(monday.plusDays(-1).nameIn(t, monday), 'امبارح');
    });

    test('names an earlier day of the past week by its weekday', () {
      expect(monday.plusDays(-4).nameIn(t, monday), 'يوم الخميس');
    });

    test('names a day older than a week by its date, left to right', () {
      expect(
        monday.plusDays(-7).nameIn(t, monday),
        'يوم ${'2026-11-30'.leftToRightDate}',
      );
    });
  });
}
