import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_app_bar.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const buttons = [
    ServantNotebookAppBarKeys.ownRuleButton,
    ServantNotebookAppBarKeys.medalsButton,
    ServantNotebookAppBarKeys.accountButton,
  ];

  // The test font is far shorter than Cairo, which is what overflows the bar.
  setUpAll(() async {
    final cairo = FontLoader('Cairo')
      ..addFont(rootBundle.load('assets/fonts/Cairo-VariableFont.ttf'));
    await cairo.load();
  });

  group('ServantNotebookAppBar', () {
    testWidgets('the rule, medals and account buttons open their pages', (
      tester,
    ) async {
      final opened = <Key>[];
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantNotebookAppBar(
          isBeta: false,
          onOpenOwnRule: () => opened.add(buttons[0]),
          onOpenMedals: () => opened.add(buttons[1]),
          onOpenAccount: () => opened.add(buttons[2]),
        ),
      );

      for (final button in buttons) {
        await tester.tap(find.byKey(button));
      }
      await tester.pump();

      expect(opened, buttons);
    });

    testWidgets('has «إجاباتي» only when there is a page for it', (
      tester,
    ) async {
      var opened = 0;
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantNotebookAppBar(isBeta: false),
      );
      expect(
        find.byKey(ServantNotebookAppBarKeys.ownAnswersButton),
        findsNothing,
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantNotebookAppBar(isBeta: false, onOpenOwnAnswers: () => opened++),
      );
      await tester.tap(find.byKey(ServantNotebookAppBarKeys.ownAnswersButton));

      expect(opened, 1);
    });

    for (final (width, scale, dark) in [
      (320.0, 2.0, false),
      (320.0, 2.0, true),
      (360.0, 1.3, false),
    ]) {
      testWidgets(
        'keeps four buttons and its whole title on a ${width.toInt()} '
        'wide phone at text $scale, ${dark ? 'dark' : 'light'}',
        (
          tester,
        ) async {
          tester.view
            ..physicalSize = Size(width, 640)
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await SpiritualNotebookTestApp.pump(
            tester,
            const Scaffold(key: ValueKey(#home)),
            theme: NotebookContrast.appTheme(dark: dark),
          );
          Navigator.of(tester.element(find.byKey(const ValueKey(#home)))).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: ServantNotebookAppBar(
                  isBeta: true,
                  onOpenOwnRule: () {},
                  onOpenOwnAnswers: () {},
                  onOpenMedals: () {},
                  onOpenAccount: () {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          final title = find.byKey(ServantNotebookAppBarKeys.title);
          final paragraph = tester.renderObject<RenderParagraph>(title);
          expect(paragraph.didExceedMaxLines, isFalse);
          final shown = tester.getRect(title);
          for (final button in [
            ...buttons,
            ServantNotebookAppBarKeys.ownAnswersButton,
          ]) {
            final rect = tester.getRect(find.byKey(button));
            expect(rect.overlaps(shown), isFalse);
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.width, greaterThanOrEqualTo(40));
          }
          expect(shown.left, greaterThanOrEqualTo(0));
          expect(shown.right, lessThanOrEqualTo(width));
          expect(shown.width, greaterThan(40));
          expect(shown.top, greaterThanOrEqualTo(0));
          final tag = find.byKey(ServantNotebookAppBarKeys.betaTag);
          expect(tester.getRect(tag).bottom, lessThanOrEqualTo(kToolbarHeight));
        },
      );
    }

    testWidgets('a button without its page is disabled', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantNotebookAppBar(isBeta: false),
      );

      for (final button in buttons) {
        expect(tester.widget<IconButton>(find.byKey(button)).onPressed, isNull);
      }
    });
  });
}
