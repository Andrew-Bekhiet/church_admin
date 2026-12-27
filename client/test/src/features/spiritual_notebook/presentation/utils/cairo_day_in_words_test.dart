import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar_EG'));

  group(r'$CairoDayInWords', () {
    const dayAndMonthByMonth = {
      1: '٣ يناير',
      2: '٣ فبراير',
      3: '٣ مارس',
      4: '٣ أبريل',
      5: '٣ مايو',
      6: '٣ يونيو',
      7: '٣ يوليو',
      8: '٣ أغسطس',
      9: '٣ سبتمبر',
      10: '٣ أكتوبر',
      11: '٣ نوفمبر',
      12: '٣ ديسمبر',
    };

    for (final MapEntry(key: month, value: dayAndMonth)
        in dayAndMonthByMonth.entries) {
      test('writes a day of month $month as «$dayAndMonth»', () {
        final day = CairoDay(year: 2026, month: month, day: 3);

        expect(day.dayAndMonth, dayAndMonth);
      });
    }

    test('writes a two-digit day in Arabic digits with no leading zero', () {
      const day = CairoDay(year: 2026, month: 12, day: 25);

      expect(day.dayAndMonth, '٢٥ ديسمبر');
    });

    test('writes a month with its year in Arabic', () {
      const day = CairoDay(year: 2026, month: 12, day: 1);

      expect(day.monthAndYear, 'ديسمبر ٢٠٢٦');
    });
  });
}
