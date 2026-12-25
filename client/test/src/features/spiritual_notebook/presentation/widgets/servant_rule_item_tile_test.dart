import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

/// One item of the rule editor: a free item by its title, a reading by its
/// book, and a switch that reads on or off.
void main() {
  const visit = RuleItem(
    key: 'c_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'زيارة مريض',
  );
  const acts = RuleItem(
    key: 'r_0000abcd',
    type: CoreItemType.count,
    target: ReadingSpec.maxChaptersPerDay,
    core: false,
    reading: ReadingSpec(
      book: 'ACT',
      bookName: 'أعمال الرسل',
      fromChapter: 1,
      toChapter: 28,
    ),
  );

  Future<void> pumpTile(WidgetTester tester, RuleItem item) =>
      SpiritualNotebookTestApp.pump(
        tester,
        ServantRuleItemTile(
          offered: item,
          selected: item,
          isSaving: false,
          onEnabledChanged: (_) {},
          onTargetChanged: (_) {},
        ),
      );

  SwitchListTile toggleOf(WidgetTester tester, RuleItem item) =>
      tester.widget<SwitchListTile>(
        find.byKey(ServantRuleItemTileKeys.toggleFor(item.key)),
      );

  testWidgets('a free item is named by its title', (tester) async {
    await pumpTile(tester, visit);

    expect((toggleOf(tester, visit).title as Text?)?.data, visit.title);
  });

  testWidgets('a reading is named by its book and shows its chapters', (
    tester,
  ) async {
    await pumpTile(tester, acts);
    final toggle = toggleOf(tester, acts);

    expect(
      ((toggle.title as Text?)?.data, (toggle.subtitle as Text?)?.data),
      (acts.reading?.bookName, acts.reading?.chaptersInWords),
    );
  });

  testWidgets('a reading at 10 chapters a day cannot ask more', (
    tester,
  ) async {
    await pumpTile(tester, acts);

    expect(
      tester
          .widget<IconButton>(
            find.byKey(ServantRuleItemTileKeys.incrementTargetFor(acts.key)),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('a counted item at 1000 a day cannot ask more', (tester) async {
    const jesusPrayer = RuleItem(
      key: 'jesus_prayer',
      type: CoreItemType.count,
      target: 1000,
      core: false,
    );

    await pumpTile(tester, jesusPrayer);

    expect(
      tester
          .widget<IconButton>(
            find.byKey(
              ServantRuleItemTileKeys.incrementTargetFor(jesusPrayer.key),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('a switch that is on does not look like one that is off', (
    tester,
  ) async {
    await pumpTile(tester, visit);
    final toggle = toggleOf(tester, visit);

    expect(
      (toggle.activeTrackColor, toggle.activeThumbColor),
      isNot((toggle.inactiveTrackColor, toggle.inactiveThumbColor)),
    );
  });
}
