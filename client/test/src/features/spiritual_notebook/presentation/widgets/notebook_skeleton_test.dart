import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('NotebookSkeleton', () {
    const key = ValueKey('skeleton');
    const pulseStep = Duration(milliseconds: 450);
    const cards = NotebookSkeleton(
      key: key,
      shape: NotebookSkeletonShape.cards,
    );

    double opacityOf(WidgetTester tester) => tester
        .widget<FadeTransition>(find.byKey(NotebookSkeletonKeys.pulse))
        .opacity
        .value;

    for (final shape in NotebookSkeletonShape.values) {
      testWidgets('${shape.name} fits a small phone as a page', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 480)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await SpiritualNotebookTestApp.pump(
          tester,
          NotebookSkeleton.page(shape: shape),
        );

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a part of a page is as tall as its blocks', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ListView(
          children: const [
            NotebookSkeleton(key: key, shape: NotebookSkeletonShape.section),
          ],
        ),
      );

      expect(tester.getSize(find.byKey(key)).height, 24 + 12 + 84);
    });

    testWidgets('a screen reader hears that it is loading', (tester) async {
      final semantics = tester.ensureSemantics();

      await SpiritualNotebookTestApp.pump(tester, cards);

      expect(
        tester.getSemantics(find.byKey(key)),
        isSemantics(label: NotebookSkeleton.semanticLabel),
      );
      semantics.dispose();
    });

    for (final isDark in [false, true]) {
      testWidgets('its blocks stand out from the ${isDark ? 'dark' : 'light'} '
          'background of the app', (tester) async {
        final theme = NotebookContrast.appTheme(dark: isDark);
        final background = theme.scaffoldBackgroundColor;

        await SpiritualNotebookTestApp.pump(tester, cards, theme: theme);

        final block = tester.widget<DecoratedBox>(
          find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        );
        final blockColor = switch (block.decoration) {
          ShapeDecoration(:final color?) => color,
          _ => background,
        };
        expect(blockColor.contrastAgainst(background), greaterThan(1.2));
      });
    }

    testWidgets('it pulses while it waits', (tester) async {
      await SpiritualNotebookTestApp.pump(tester, cards);
      final before = opacityOf(tester);

      await tester.pump(pulseStep);

      expect(opacityOf(tester), isNot(before));
    });

    testWidgets('it stays still when motion is turned off', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        cards,
        disableAnimations: true,
      );
      await tester.pumpAndSettle();

      expect(opacityOf(tester), 1);
    });

    testWidgets('it stops pulsing when motion is turned off while it waits', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(tester, cards);
      await tester.pump(pulseStep);

      await SpiritualNotebookTestApp.pump(
        tester,
        cards,
        disableAnimations: true,
      );
      await tester.pumpAndSettle();

      expect(opacityOf(tester), 1);
    });

    testWidgets('it starts pulsing when motion is turned back on while it '
        'waits', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        cards,
        disableAnimations: true,
      );

      await SpiritualNotebookTestApp.pump(tester, cards);
      await tester.pump(pulseStep);

      expect(opacityOf(tester), lessThan(1));
    });
  });
}
