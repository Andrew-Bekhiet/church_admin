import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_day_strip.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('RuleDayStrip', () {
    testWidgets('a day picks that day, «الكل» picks the week', (tester) async {
      final picked = <CoreWeekday?>[];
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleDayStrip(selected: CoreWeekday.wednesday, onSelected: picked.add),
      );

      await tester.tap(find.byKey(RuleDayStripKeys.dayFor(CoreWeekday.sunday)));
      await tester.tap(find.byKey(RuleDayStripKeys.all));

      expect(picked, [CoreWeekday.sunday, null]);
    });
  });
}
