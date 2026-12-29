import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_ring_counter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantRingCounter', () {
    testWidgets(
      'displays count in Arabic digits, label, and proportional ring progress',
      (tester) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          Center(
            child: ServantRingCounter(
              label: 'صلاة يسوع',
              count: 30,
              target: 50,
              onIncrement: () {},
              onDecrement: () {},
            ),
          ),
        );

        final ring = tester.widget<CircularProgressIndicator>(
          find.byKey(ServantRingCounterKeys.ring),
        );
        final countText = tester.widget<Text>(
          find.byKey(ServantRingCounterKeys.count),
        );
        final labelText = tester.widget<Text>(
          find.byKey(ServantRingCounterKeys.label),
        );
        final progressText = tester.widget<Text>(
          find.byKey(ServantRingCounterKeys.progressText),
        );

        expect(countText.data, '٣٠');
        expect(labelText.data, 'صلاة يسوع');
        expect(progressText.data, '٣٠ من ٥٠');
        expect(ring.value, closeTo(0.6, 0.001));
        expect(find.byKey(ServantRingCounterKeys.completeCheck), findsNothing);
      },
    );

    testWidgets(
      'shows complete success color, check icon, and capped progress when count reaches target',
      (tester) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          Center(
            child: ServantRingCounter(
              label: 'الميطانيات',
              count: 15,
              target: 12,
              onIncrement: () {},
              onDecrement: () {},
            ),
          ),
        );

        final ring = tester.widget<CircularProgressIndicator>(
          find.byKey(ServantRingCounterKeys.ring),
        );
        final context = tester.element(find.byKey(ServantRingCounterKeys.ring));
        final notebookColors = SpiritualNotebookColors.of(context);

        expect(ring.value, 1.0);
        expect(ring.color, notebookColors.success);
        expect(
          find.byKey(ServantRingCounterKeys.completeCheck),
          findsOneWidget,
        );
      },
    );

    testWidgets('increment and decrement buttons fire their callbacks', (
      tester,
    ) async {
      int increments = 0;
      int decrements = 0;

      await SpiritualNotebookTestApp.pump(
        tester,
        Center(
          child: ServantRingCounter(
            label: 'الميطانيات',
            count: 7,
            target: 12,
            onIncrement: () => increments++,
            onDecrement: () => decrements++,
          ),
        ),
      );

      await tester.tap(find.byKey(ServantRingCounterKeys.incrementButton));
      await tester.tap(find.byKey(ServantRingCounterKeys.decrementButton));
      await tester.pump();

      expect(increments, 1);
      expect(decrements, 1);
    });

    testWidgets('disables decrement button when count is zero', (tester) async {
      bool decremented = false;
      bool incremented = false;

      await SpiritualNotebookTestApp.pump(
        tester,
        Center(
          child: ServantRingCounter(
            label: 'صلاة يسوع',
            count: 0,
            target: 50,
            onIncrement: () => incremented = true,
            onDecrement: () => decremented = true,
          ),
        ),
      );

      final decrementButton = tester.widget<IconButton>(
        find.byKey(ServantRingCounterKeys.decrementButton),
      );
      expect(decrementButton.onPressed, isNull);

      await tester.tap(find.byKey(ServantRingCounterKeys.decrementButton));
      await tester.tap(find.byKey(ServantRingCounterKeys.incrementButton));
      await tester.pump();

      expect(decremented, isFalse);
      expect(incremented, isTrue);
    });

    testWidgets('without callbacks both buttons are disabled', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const Center(
          child: ServantRingCounter(
            label: 'صلاة يسوع',
            count: 10,
            target: 50,
            onIncrement: null,
            onDecrement: null,
          ),
        ),
      );

      final incrementButton = tester.widget<IconButton>(
        find.byKey(ServantRingCounterKeys.incrementButton),
      );
      final decrementButton = tester.widget<IconButton>(
        find.byKey(ServantRingCounterKeys.decrementButton),
      );
      expect(incrementButton.onPressed, isNull);
      expect(decrementButton.onPressed, isNull);
    });

    testWidgets('the plus button stops at the target', (tester) async {
      bool incremented = false;

      await SpiritualNotebookTestApp.pump(
        tester,
        Center(
          child: ServantRingCounter(
            label: 'الميطانيات',
            count: 12,
            target: 12,
            onIncrement: () => incremented = true,
            onDecrement: () {},
          ),
        ),
      );

      await tester.tap(find.byKey(ServantRingCounterKeys.incrementButton));
      await tester.pump();

      expect(incremented, isFalse);
    });

    testWidgets(
      'announces the ring progress once without duplicating the visible count',
      (tester) async {
        final handle = tester.ensureSemantics();

        await SpiritualNotebookTestApp.pump(
          tester,
          Center(
            child: ServantRingCounter(
              label: 'صلاة يسوع',
              count: 10,
              target: 50,
              onIncrement: () {},
              onDecrement: () {},
            ),
          ),
        );

        expect(
          tester
              .getSemantics(find.byKey(ServantRingCounterKeys.ringSemantics))
              .label,
          'صلاة يسوع: ١٠ من ٥٠',
        );

        await SpiritualNotebookTestApp.pump(
          tester,
          Center(
            child: ServantRingCounter(
              label: 'الميطانيات',
              count: 15,
              target: 12,
              onIncrement: () {},
              onDecrement: () {},
            ),
          ),
        );

        expect(
          tester
              .getSemantics(find.byKey(ServantRingCounterKeys.ringSemantics))
              .label,
          'الميطانيات: ١٥ من ١٢، مكتمل',
        );

        handle.dispose();
      },
    );

    testWidgets(
      'meets button touch target sizes and exposes Arabic semantics labels',
      (tester) async {
        final handle = tester.ensureSemantics();

        await SpiritualNotebookTestApp.pump(
          tester,
          Center(
            child: ServantRingCounter(
              label: 'صلاة يسوع',
              count: 10,
              target: 50,
              onIncrement: () {},
              onDecrement: () {},
            ),
          ),
        );

        final incrementSize = tester.getSize(
          find.byKey(ServantRingCounterKeys.incrementButton),
        );
        final decrementSize = tester.getSize(
          find.byKey(ServantRingCounterKeys.decrementButton),
        );

        expect(incrementSize.width, greaterThanOrEqualTo(56));
        expect(incrementSize.height, greaterThanOrEqualTo(56));
        expect(decrementSize.width, greaterThanOrEqualTo(48));
        expect(decrementSize.height, greaterThanOrEqualTo(48));

        final incrementSemantics = tester.getSemantics(
          find.byKey(ServantRingCounterKeys.incrementButton),
        );
        final decrementSemantics = tester.getSemantics(
          find.byKey(ServantRingCounterKeys.decrementButton),
        );

        expect(incrementSemantics.tooltip, 'زيادة صلاة يسوع');
        expect(incrementSemantics.label, isEmpty);
        expect(decrementSemantics.tooltip, 'إنقاص صلاة يسوع');
        expect(decrementSemantics.label, isEmpty);

        handle.dispose();
      },
    );
  });
}
