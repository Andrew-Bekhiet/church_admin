import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ServantNotebookColors', () {
    test('light and dark palettes define distinct tokens', () {
      expect(
        ServantNotebookColors.light.success,
        isNot(ServantNotebookColors.dark.success),
      );
      expect(
        ServantNotebookColors.light.warning,
        isNot(ServantNotebookColors.dark.warning),
      );
      expect(
        ServantNotebookColors.light.danger,
        isNot(ServantNotebookColors.dark.danger),
      );
      expect(
        ServantNotebookColors.light.neutral,
        isNot(ServantNotebookColors.dark.neutral),
      );
    });

    testWidgets(
      'of falls back to light or dark palette based on ThemeData brightness',
      (tester) async {
        ServantNotebookColors? lightResolved;
        ServantNotebookColors? darkResolved;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(),
            home: Builder(
              builder: (context) {
                lightResolved = ServantNotebookColors.of(context);

                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(lightResolved, ServantNotebookColors.light);

        await tester.pumpWidget(
          MaterialApp(
            key: const ValueKey('dark'),
            theme: ThemeData.dark(),
            home: Builder(
              builder: (context) {
                darkResolved = ServantNotebookColors.of(context);

                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(darkResolved, ServantNotebookColors.dark);
      },
    );

    testWidgets(
      'of returns registered ThemeExtension when present',
      (tester) async {
        const customSuccess = Color(0xFF00AA55);
        final custom = ServantNotebookColors.light.copyWith(
          success: customSuccess,
        );
        ServantNotebookColors? resolved;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light().copyWith(extensions: [custom]),
            home: Builder(
              builder: (context) {
                resolved = ServantNotebookColors.of(context);

                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(resolved?.success, customSuccess);
      },
    );

    test('copyWith overrides specified colors and preserves others', () {
      const overrideColor = Color(0xFF123456);
      final updated = ServantNotebookColors.light.copyWith(
        danger: overrideColor,
      );

      expect(updated.danger, overrideColor);
      expect(updated.success, ServantNotebookColors.light.success);
      expect(updated.neutral, ServantNotebookColors.light.neutral);
    });

    test('lerp handles null and interpolates between light and dark', () {
      expect(
        ServantNotebookColors.light.lerp(null, 0.5),
        ServantNotebookColors.light,
      );

      final midpoint = ServantNotebookColors.light.lerp(
        ServantNotebookColors.dark,
        0.5,
      );
      expect(
        midpoint.success,
        Color.lerp(
          ServantNotebookColors.light.success,
          ServantNotebookColors.dark.success,
          0.5,
        ),
      );
      expect(
        midpoint.dangerContainer,
        Color.lerp(
          ServantNotebookColors.light.dangerContainer,
          ServantNotebookColors.dark.dangerContainer,
          0.5,
        ),
      );
    });

    test('thirstColor and thirstContainerColor map every TreeThirstState', () {
      const colors = ServantNotebookColors.light;

      expect(colors.thirstColor(TreeThirstState.watered), colors.success);
      expect(colors.thirstColor(TreeThirstState.thirsty), colors.warning);
      expect(colors.thirstColor(TreeThirstState.wilting), colors.danger);
      expect(colors.thirstColor(TreeThirstState.lastDay), colors.danger);
      expect(colors.thirstColor(TreeThirstState.dead), colors.danger);
      expect(colors.thirstColor(TreeThirstState.none), colors.neutral);

      expect(
        colors.thirstContainerColor(TreeThirstState.watered),
        colors.successContainer,
      );
      expect(
        colors.thirstContainerColor(TreeThirstState.thirsty),
        colors.warningContainer,
      );
      expect(
        colors.thirstContainerColor(TreeThirstState.wilting),
        colors.dangerContainer,
      );
      expect(
        colors.thirstContainerColor(TreeThirstState.lastDay),
        colors.dangerContainer,
      );
      expect(
        colors.thirstContainerColor(TreeThirstState.dead),
        colors.dangerContainer,
      );
      expect(
        colors.thirstContainerColor(TreeThirstState.none),
        colors.neutralContainer,
      );
    });

    test(
      'statusDotColor returns neutral for unlinked and thirstColor for linked',
      () {
        const colors = ServantNotebookColors.light;
        const unlinked = CohortMemberSummary(
          personRef: 'person-1',
          linked: false,
          markedToday: false,
          completeDays7d: 0,
          streak: 0,
          level: 1,
          part: 1,
          needsEncouragement: false,
          treeThirstState: TreeThirstState.watered,
        );
        const linkedWilting = CohortMemberSummary(
          personRef: 'person-2',
          linked: true,
          markedToday: false,
          completeDays7d: 1,
          streak: 0,
          level: 1,
          part: 1,
          needsEncouragement: true,
          treeThirstState: TreeThirstState.wilting,
        );

        expect(colors.statusDotColor(unlinked), colors.neutral);
        expect(colors.statusDotColor(linkedWilting), colors.danger);
      },
    );
  });

  group('ServantStatCard accessibility', () {
    testWidgets(
      'exposes semantic label, hint, button role, and 48dp minimum touch target '
      'when tappable',
      (tester) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: ServantStatCard(
                  value: '4',
                  label: 'محتاجين متابعة',
                  semanticHint: 'اضغط لعرض المحتاجين متابعة',
                  onTap: () {},
                ),
              ),
            ),
          ),
        );

        final size = tester.getSize(find.byType(ServantStatCard));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));

        final semantics = tester.getSemantics(find.byType(ServantStatCard));
        expect(semantics.label, contains('محتاجين متابعة: 4'));
        expect(semantics.hint, 'اضغط لعرض المحتاجين متابعة');
        expect(semantics, isSemantics(isButton: true));
        expect(
          tester.getSemantics(
            find.descendant(
              of: find.byType(ServantStatCard),
              matching: find.byType(InkWell),
            ),
          ),
          isSemantics(hasTapAction: true),
        );

        handle.dispose();
      },
    );
  });

  group('ServantWeekStrip accessibility', () {
    testWidgets(
      'exposes day semantics, selected state, and 48dp minimum touch targets',
      (tester) async {
        final handle = tester.ensureSemantics();
        const days = [
          DayRangeItem(day: '2026-11-29', complete: true, marked: true),
          DayRangeItem(day: '2026-11-30', complete: false, marked: true),
          DayRangeItem(day: '2026-12-01', complete: false, marked: false),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: ServantWeekStrip(
                  days: days,
                  selectedDay: '2026-11-29',
                  daySemanticHint: 'اضغط لعرض علامات اليوم',
                  onDaySelected: (_) {},
                ),
              ),
            ),
          ),
        );

        for (final dayItem in days) {
          final dayFinder = find.byKey(
            ServantWeekStripKeys.dayFor(dayItem.day),
          );
          final size = tester.getSize(dayFinder);
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }

        final firstDaySemantics = tester.getSemantics(
          find.byKey(ServantWeekStripKeys.dayFor('2026-11-29')),
        );
        expect(firstDaySemantics.label, contains('يوم 2026-11-29: مكتمل'));
        expect(firstDaySemantics.hint, 'اضغط لعرض علامات اليوم');
        expect(
          firstDaySemantics,
          isSemantics(
            isButton: true,
            hasSelectedState: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );

        final secondDaySemantics = tester.getSemantics(
          find.byKey(ServantWeekStripKeys.dayFor('2026-11-30')),
        );
        expect(
          secondDaySemantics.label,
          contains('يوم 2026-11-30: معلّم جزئياً'),
        );

        final thirdDaySemantics = tester.getSemantics(
          find.byKey(ServantWeekStripKeys.dayFor('2026-12-01')),
        );
        expect(thirdDaySemantics.label, contains('يوم 2026-12-01: غير معلّم'));

        handle.dispose();
      },
    );
  });
}
