import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotebookItemCatalog on a rule', () {
    for (final (count, unit) in [
      (1, 'إصحاح'),
      (3, 'إصحاحات'),
      (12, 'إصحاح'),
    ]) {
      test('$count beside the Bible counts «$unit»', () {
        expect(NotebookItemCatalog.unitFor(t, 'bible', count: count), unit);
      });
    }
  });
}
