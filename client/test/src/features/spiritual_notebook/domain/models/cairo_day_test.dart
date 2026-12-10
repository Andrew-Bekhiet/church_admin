import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

      expect(sunday?.weekday, 0);
    });

    test('crosses a month when adding days', () {
      final day = CairoDay.tryParseWire('2026-11-30')?.plusDays(1);

      expect(day?.wire, '2026-12-01');
    });

    test('reads nothing from a value that is not a day', () {
      expect(CairoDay.tryParseWire('not a day'), isNull);
    });
  });
}
