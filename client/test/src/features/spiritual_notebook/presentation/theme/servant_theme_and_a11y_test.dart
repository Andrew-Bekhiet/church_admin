import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SpiritualNotebookColors', () {
    final customScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6750A4),
    );

    testWidgets('of uses the colours the theme registered', (tester) async {
      final registered = SpiritualNotebookColors.from(customScheme);
      SpiritualNotebookColors? resolved;

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            theme: ThemeData.light().copyWith(extensions: [registered]),
            home: Builder(
              builder: (context) {
                resolved = SpiritualNotebookColors.of(context);

                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(resolved, same(registered));
    });

    testWidgets(
      'of derives the colours from the theme when none are registered',
      (tester) async {
        SpiritualNotebookColors? resolved;

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              theme: ThemeData(colorScheme: customScheme),
              home: Builder(
                builder: (context) {
                  resolved = SpiritualNotebookColors.of(context);

                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );

        expect(resolved?.danger, customScheme.error);
      },
    );

    test('an unlinked member is neutral and a wilting one is in danger', () {
      final colors = SpiritualNotebookColors.forBrightness(Brightness.light);
      const unlinked = CohortMemberSummary(
        personRef: 'person-1',
        linked: false,
        markedToday: false,
        completeDaysLast7: 0,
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
        completeDaysLast7: 1,
        streak: 0,
        level: 1,
        part: 1,
        needsEncouragement: true,
        treeThirstState: TreeThirstState.wilting,
      );

      expect(colors.statusDotColor(unlinked), colors.neutral);
      expect(colors.statusDotColor(linkedWilting), colors.danger);
    });
  });

  group('ServantStatCard accessibility', () {
    testWidgets(
      'exposes semantic label, hint, button role, and 48dp minimum touch target '
      'when tappable',
      (tester) async {
        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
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
          TranslationProvider(
            child: MaterialApp(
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
        expect(firstDaySemantics.label, contains('يوم الأحد ٢٩: مكتمل'));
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
          contains('يوم الإثنين ٣٠: معلّم جزئياً'),
        );

        final thirdDaySemantics = tester.getSemantics(
          find.byKey(ServantWeekStripKeys.dayFor('2026-12-01')),
        );
        expect(thirdDaySemantics.label, contains('يوم الثلاثاء ١: غير معلّم'));

        handle.dispose();
      },
    );
  });
}
