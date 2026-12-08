import 'package:church_admin/church_admin.dart';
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
        MaterialApp(
          theme: ThemeData.light().copyWith(extensions: [registered]),
          home: Builder(
            builder: (context) {
              resolved = SpiritualNotebookColors.of(context);

              return const SizedBox.shrink();
            },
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
          MaterialApp(
            theme: ThemeData(colorScheme: customScheme),
            home: Builder(
              builder: (context) {
                resolved = SpiritualNotebookColors.of(context);

                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(resolved?.danger, customScheme.error);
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
