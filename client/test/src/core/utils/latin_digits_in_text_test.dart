import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a number typed in Arabic-Indic or Persian digits reads in Latin '
      'digits, the rest as written', () {
    expect(
      ['٣٢٠', '۳۲۰', '٣٢٠ص'].map((text) => text.withLatinDigits),
      ['320', '320', '320ص'],
    );
  });
}
