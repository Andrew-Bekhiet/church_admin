import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_seven_day_strip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantSevenDayStrip', () {
    test('rejects days lists whose length is not 7', () {
      expect(
        () => ServantSevenDayStrip(days: const [true, false]),
        throwsAssertionError,
      );
      expect(
        () => ServantSevenDayStrip(
          days: const [true, true, true, true, true, true, true, false],
        ),
        throwsAssertionError,
      );
    });

    testWidgets(
      'fills complete days with success color, outlines incomplete ones, and rings today',
      (tester) async {
        const days = [true, false, true, false, true, false, true];

        await SpiritualNotebookTestApp.pump(
          tester,
          Center(child: ServantSevenDayStrip(days: days)),
        );

        final context = tester.element(
          find.byKey(ServantSevenDayStripKeys.self),
        );
        final notebookColors = SpiritualNotebookColors.of(context);
        final colorScheme = ColorScheme.of(context);

        for (final (index, isComplete) in days.indexed) {
          final box = tester.widget<DecoratedBox>(
            find.byKey(ServantSevenDayStripKeys.cellFor(index)),
          );
          final decoration = box.decoration as BoxDecoration;
          if (isComplete) {
            expect(decoration.color, notebookColors.success);
            expect(decoration.border, isNull);
          } else {
            expect(decoration.color, isNull);
            expect(decoration.border, isNotNull);
            expect(decoration.border?.top.color, colorScheme.outline);
          }
        }

        final ringFinder = find.byKey(ServantSevenDayStripKeys.todayRing);
        expect(ringFinder, findsOneWidget);
        expect(
          find.descendant(
            of: ringFinder,
            matching: find.byKey(ServantSevenDayStripKeys.cellFor(6)),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: ringFinder,
            matching: find.byKey(ServantSevenDayStripKeys.cellFor(0)),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('announces completed count in Arabic digits out of 7', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await SpiritualNotebookTestApp.pump(
        tester,
        Center(
          child: ServantSevenDayStrip(
            days: const [true, true, false, true, true, false, true],
          ),
        ),
      );

      final semantics = tester.getSemantics(
        find.byKey(ServantSevenDayStripKeys.self),
      );
      expect(semantics.label, 'كمّل ٥ من ٧ أيام');
      handle.dispose();
    });
  });
}
