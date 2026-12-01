import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const prayerPrime = RuleItem(
    key: 'prayer_prime',
    type: 'check',
    target: 1,
    core: true,
  );
  const bibleChapters = RuleItem(
    key: 'bible_chapters',
    type: 'count',
    target: 2,
    core: true,
  );
  const prayerVespers = RuleItem(
    key: 'prayer_vespers',
    type: 'check',
    target: 1,
    core: false,
  );

  const rule = RuleView(
    source: 'servant',
    setByKind: 'servant',
    weekdays: [
      RuleWeekday(weekday: 0, items: [prayerPrime, bibleChapters]),
      RuleWeekday(
        weekday: 1,
        items: [
          RuleItem(key: 'bible_chapters', type: 'count', target: 3, core: true),
          prayerVespers,
        ],
      ),
    ],
    offeredItems: [prayerPrime, bibleChapters, prayerVespers],
  );

  group('ServantRuleEditor', () {
    testWidgets(
      'renders effective date chips, 7 weekday chips, offered items, and save button',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantRuleEditor(
                  rule: rule,
                  isSaving: false,
                  onSave: (_, _) {},
                ),
              ),
            ),
          ),
        );

        expect(
          find.byKey(ServantRuleEditorKeys.effectiveTodayChip),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantRuleEditorKeys.effectiveTomorrowChip),
          findsOneWidget,
        );
        expect(find.text('اليوم'), findsOneWidget);
        expect(find.text('غداً'), findsOneWidget);

        for (int day = 0; day < 7; day++) {
          expect(
            find.byKey(ServantRuleEditorKeys.weekdayChipFor(day)),
            findsOneWidget,
          );
        }

        for (final item in rule.offeredItems) {
          expect(
            find.byKey(ServantRuleEditorKeys.itemToggleFor(item.key)),
            findsOneWidget,
          );
        }

        expect(find.byKey(ServantRuleEditorKeys.saveButton), findsOneWidget);
      },
    );

    testWidgets(
      'switching weekday chip displays that weekday items and target values',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantRuleEditor(
                  rule: rule,
                  isSaving: false,
                  onSave: (_, _) {},
                ),
              ),
            ),
          ),
        );

        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(
                  ServantRuleEditorKeys.itemToggleFor(prayerPrime.key),
                ),
              )
              .value,
          isTrue,
        );
        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(
                  ServantRuleEditorKeys.itemToggleFor(prayerVespers.key),
                ),
              )
              .value,
          isFalse,
        );
        expect(find.text('الهدف: 2'), findsOneWidget);

        await tester.tap(find.byKey(ServantRuleEditorKeys.weekdayChipFor(1)));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(
                  ServantRuleEditorKeys.itemToggleFor(prayerPrime.key),
                ),
              )
              .value,
          isFalse,
        );
        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(
                  ServantRuleEditorKeys.itemToggleFor(prayerVespers.key),
                ),
              )
              .value,
          isTrue,
        );
        expect(find.text('الهدف: 3'), findsOneWidget);
      },
    );

    testWidgets(
      'toggling items and adjusting count target updates saved weekdays and enforces minimum target 1',
      (tester) async {
        final fixedNow = DateTime.utc(2026, 12, 1, 9);
        String? savedEffectiveDate;
        List<RuleWeekday>? savedWeekdays;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantRuleEditor(
                  rule: rule,
                  isSaving: false,
                  onSave: (effectiveDate, weekdays) {
                    savedEffectiveDate = effectiveDate;
                    savedWeekdays = weekdays;
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(
          find.byKey(ServantRuleEditorKeys.effectiveTomorrowChip),
        );
        await tester.pump();

        await tester.tap(
          find.byKey(ServantRuleEditorKeys.itemToggleFor(prayerPrime.key)),
        );
        await tester.pump();

        await tester.tap(
          find.byKey(ServantRuleEditorKeys.itemToggleFor(prayerVespers.key)),
        );
        await tester.pump();

        final decrementFinder = find.byKey(
          ServantRuleEditorKeys.decrementTargetFor(bibleChapters.key),
        );
        final incrementFinder = find.byKey(
          ServantRuleEditorKeys.incrementTargetFor(bibleChapters.key),
        );

        await tester.tap(decrementFinder);
        await tester.pump();
        expect(find.text('الهدف: 1'), findsOneWidget);
        expect(tester.widget<IconButton>(decrementFinder).onPressed, isNull);

        await tester.tap(incrementFinder);
        await tester.pump();
        await tester.tap(incrementFinder);
        await tester.pump();
        expect(find.text('الهدف: 3'), findsOneWidget);

        await withClock(Clock.fixed(fixedNow), () async {
          await tester.tap(find.byKey(ServantRuleEditorKeys.saveButton));
          await tester.pump();
        });

        expect(savedEffectiveDate, '2026-12-02');
        expect(savedWeekdays, hasLength(7));

        final dayZeroItems = savedWeekdays?.first.items ?? const <RuleItem>[];
        expect(
          dayZeroItems.map((i) => i.key),
          isNot(contains(prayerPrime.key)),
        );
        expect(dayZeroItems.map((i) => i.key), contains(prayerVespers.key));
        expect(
          dayZeroItems.firstWhere((i) => i.key == bibleChapters.key).target,
          3,
        );
      },
    );

    testWidgets(
      'target stepper buttons meet 48dp minimum touch target and expose Arabic tooltips',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ServantRuleEditor(
                  rule: rule,
                  isSaving: false,
                  onSave: (_, _) {},
                ),
              ),
            ),
          ),
        );

        final decrementFinder = find.byKey(
          ServantRuleEditorKeys.decrementTargetFor(bibleChapters.key),
        );
        final incrementFinder = find.byKey(
          ServantRuleEditorKeys.incrementTargetFor(bibleChapters.key),
        );

        final decrementSize = tester.getSize(decrementFinder);
        final incrementSize = tester.getSize(incrementFinder);

        expect(decrementSize.width, greaterThanOrEqualTo(48));
        expect(decrementSize.height, greaterThanOrEqualTo(48));
        expect(incrementSize.width, greaterThanOrEqualTo(48));
        expect(incrementSize.height, greaterThanOrEqualTo(48));

        expect(
          tester.widget<IconButton>(decrementFinder).tooltip,
          'تقليل الهدف',
        );
        expect(
          tester.widget<IconButton>(incrementFinder).tooltip,
          'زيادة الهدف',
        );
      },
    );

    testWidgets('disables save button while saving', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ServantRuleEditor(
                rule: rule,
                isSaving: true,
                onSave: (_, _) {},
              ),
            ),
          ),
        ),
      );

      final saveButton = tester.widget<FilledButton>(
        find.byKey(ServantRuleEditorKeys.saveButton),
      );
      expect(saveButton.onPressed, isNull);
    });
  });
}
