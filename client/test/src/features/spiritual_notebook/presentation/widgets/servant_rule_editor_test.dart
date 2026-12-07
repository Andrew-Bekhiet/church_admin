import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantRuleEditor', () {
    const bible = RuleItem(
      key: 'bible',
      type: CoreItemType.count,
      target: 2,
      core: true,
    );

    testWidgets("«اليوم» saves from today in Cairo, not the phone's date", (
      tester,
    ) async {
      CairoDay? savedFrom;
      const rule = RuleView(
        source: RuleSource.program,
        setByKind: 'program',
        weekdays: [],
        offeredItems: [bible],
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRuleEditor(
          rule: rule,
          isSaving: false,
          onSave: (effectiveDate, _) => savedFrom = effectiveDate,
        ),
      );
      // 22:30 UTC on 30 November is already 1 December in Cairo.
      withClock(
        Clock.fixed(DateTime.utc(2026, 11, 30, 22, 30)),
        () => tester
            .widget<FilledButton>(find.byKey(ServantRuleEditorKeys.saveButton))
            .onPressed
            ?.call(),
      );

      expect(savedFrom, const CairoDay(year: 2026, month: 12, day: 1));
    });

    testWidgets('«غداً» saves from the next Cairo day', (tester) async {
      CairoDay? savedFrom;
      const rule = RuleView(
        source: RuleSource.program,
        setByKind: 'program',
        weekdays: [],
        offeredItems: [bible],
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRuleEditor(
          rule: rule,
          isSaving: false,
          onSave: (effectiveDate, _) => savedFrom = effectiveDate,
        ),
      );
      await tester.tap(find.byKey(ServantRuleEditorKeys.effectiveTomorrowChip));
      await tester.pump();
      withClock(
        Clock.fixed(DateTime.utc(2026, 11, 30, 22, 30)),
        () => tester
            .widget<FilledButton>(find.byKey(ServantRuleEditorKeys.saveButton))
            .onPressed
            ?.call(),
      );

      expect(savedFrom, const CairoDay(year: 2026, month: 12, day: 2));
    });

    testWidgets("changing a day's target saves it on that day only", (
      tester,
    ) async {
      List<RuleWeekday>? saved;
      const rule = RuleView(
        source: RuleSource.personal,
        setByKind: 'account',
        weekdays: [
          RuleWeekday(weekday: 0, items: [bible]),
          RuleWeekday(
            weekday: 1,
            items: [
              RuleItem(
                key: 'bible',
                type: CoreItemType.count,
                target: 5,
                core: true,
              ),
            ],
          ),
        ],
        offeredItems: [bible],
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRuleEditor(
          rule: rule,
          isSaving: false,
          onSave: (_, weekdays) => saved = weekdays,
        ),
      );
      await tester.tap(
        find.byKey(ServantRuleItemTileKeys.incrementTargetFor('bible')),
      );
      await tester.pump();
      await tester.tap(find.byKey(ServantRuleEditorKeys.saveButton));

      expect(saved?[0].items.single.target, 3);
      expect(saved?[1].items.single.target, 5);
    });

    testWidgets('a target never goes under 1', (tester) async {
      List<RuleWeekday>? saved;
      const rule = RuleView(
        source: RuleSource.personal,
        setByKind: 'account',
        weekdays: [
          RuleWeekday(
            weekday: 0,
            items: [
              RuleItem(
                key: 'bible',
                type: CoreItemType.count,
                target: 1,
                core: true,
              ),
            ],
          ),
        ],
        offeredItems: [bible],
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRuleEditor(
          rule: rule,
          isSaving: false,
          onSave: (_, weekdays) => saved = weekdays,
        ),
      );
      await tester.tap(
        find.byKey(ServantRuleItemTileKeys.decrementTargetFor('bible')),
      );
      await tester.pump();
      await tester.tap(find.byKey(ServantRuleEditorKeys.saveButton));

      expect(saved?[0].items.single.target, 1);
    });

    testWidgets('an item switched off is left out of its day', (tester) async {
      List<RuleWeekday>? saved;
      const rule = RuleView(
        source: RuleSource.personal,
        setByKind: 'account',
        weekdays: [
          RuleWeekday(weekday: 0, items: [bible]),
        ],
        offeredItems: [bible],
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRuleEditor(
          rule: rule,
          isSaving: false,
          onSave: (_, weekdays) => saved = weekdays,
        ),
      );
      await tester.tap(find.byKey(ServantRuleItemTileKeys.toggleFor('bible')));
      await tester.pump();
      await tester.tap(find.byKey(ServantRuleEditorKeys.saveButton));

      expect(saved?[0].items, isEmpty);
    });

    testWidgets('while saving, saving again does nothing', (tester) async {
      int saves = 0;
      const rule = RuleView(
        source: RuleSource.program,
        setByKind: 'program',
        weekdays: [],
        offeredItems: [bible],
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRuleEditor(
          rule: rule,
          isSaving: true,
          onSave: (_, _) => saves++,
        ),
      );
      await tester.tap(find.byKey(ServantRuleEditorKeys.saveButton));

      expect(saves, 0);
    });
  });
}
