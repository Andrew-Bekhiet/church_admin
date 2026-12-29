import 'package:church_admin/src/core/utils/arabic_digits_in_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar_EG'));

  test('a time from the server reads in Arabic-Indic digits', () {
    expect('20:00'.asArabicTime, '٢٠:٠٠');
  });

  test('a day from the server reads in Arabic-Indic digits', () {
    expect('2026-12-07'.asArabicDay, '٢٠٢٦-١٢-٠٧');
  });

  test('a text that is not a time or a day keeps its words, its digits in '
      'Arabic-Indic', () {
    expect(
      ['بعد 5 دقايق'.asArabicTime, 'قريبا 2'.asArabicDay],
      ['بعد ٥ دقايق', 'قريبا ٢'],
    );
  });

  test('a phone keeps every digit in the order written, leading zeros '
      'included', () {
    expect('+20 0100'.withArabicDigits, '+٢٠ ٠١٠٠');
  });
}
