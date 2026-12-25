import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('RuleDayStrip', () {
    testWidgets('a day picks that day, «الكل» picks the week', (tester) async {
      final picked = <int?>[];
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleDayStrip(selected: 3, onSelected: picked.add),
      );

      await tester.tap(find.byKey(RuleDayStripKeys.dayFor(0)));
      await tester.tap(find.byKey(RuleDayStripKeys.all));

      expect(picked, [0, null]);
    });
  });
}
