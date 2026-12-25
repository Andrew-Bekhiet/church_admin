import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotebookItemCatalog on a rule', () {
    for (final (count, unit) in [
      (1, 'إصحاح'),
      (3, 'إصحاحات'),
      (12, 'إصحاح'),
    ]) {
      test('$count beside the Bible counts «$unit»', () {
        expect(NotebookItemCatalog.unitFor('bible', count: count), unit);
      });
    }

    test('a weekday this version does not know reads as its number', () {
      expect(NotebookItemCatalog.shortWeekdayLabel(9), '٩');
    });
  });
}
