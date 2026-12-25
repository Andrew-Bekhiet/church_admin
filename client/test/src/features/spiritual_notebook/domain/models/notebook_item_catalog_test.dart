import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotebookItemCatalog on a rule', () {
    for (final (key, label) in [
      ('prayer_terce', 'التالتة'),
      ('prayer_sext', 'السادسة'),
      ('prayer_none', 'التاسعة'),
      ('bible', 'إصحاح'),
      ('metanoia', 'ميطانية'),
      ('prayer_prime', 'باكر'),
    ]) {
      test('the tile of $key reads «$label»', () {
        expect(NotebookItemCatalog.tileLabelFor(key), label);
      });
    }

    test('a weekday this version does not know reads as its number', () {
      expect(NotebookItemCatalog.shortWeekdayLabel(9), '٩');
    });
  });
}
