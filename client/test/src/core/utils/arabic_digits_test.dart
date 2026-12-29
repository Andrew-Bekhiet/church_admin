import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('counts read in Arabic-Indic digits', () {
    expect([0, 9, 12].map((count) => count.inArabicDigits), ['٠', '٩', '١٢']);
  });
}
