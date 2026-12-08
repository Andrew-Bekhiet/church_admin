import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('counts read in Arabic-Indic digits', () {
    expect([0, 9, 12].map((count) => count.inArabicDigits), ['٠', '٩', '١٢']);
  });

  test('a time or a day from the server reads in Arabic-Indic digits', () {
    expect(
      ['20:00', '2026-12-07'].map((text) => text.withArabicDigits),
      ['٢٠:٠٠', '٢٠٢٦-١٢-٠٧'],
    );
  });
}
