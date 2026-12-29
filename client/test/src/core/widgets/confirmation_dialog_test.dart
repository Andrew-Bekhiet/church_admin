import 'dart:ui';

import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../material_ui_test_app.dart';

void main() {
  group('ConfirmationDialog', () {
    const screenUnder = ValueKey(#screenUnderDialog);
    const openScreen = ValueKey(#openScreen);
    const openDialog = ValueKey(#openDialog);

    late List<bool?> answers;

    setUp(() => answers = []);

    Future<void> pumpDialog(
      WidgetTester tester, {
      String explanation = 'القانون بيقف',
    }) async {
      await tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: Builder(
            builder: (context) => TextButton(
              key: openScreen,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    key: screenUnder,
                    body: TextButton(
                      key: openDialog,
                      onPressed: () async => answers.add(
                        await showDialog<bool>(
                          context: context,
                          builder: (context) => ConfirmationDialog(
                            title: 'إنهاء القانون؟',
                            explanation: explanation,
                            confirmLabel: 'إنهاء',
                          ),
                        ),
                      ),
                      child: const SizedBox.square(dimension: 48),
                    ),
                  ),
                ),
              ),
              child: const SizedBox.square(dimension: 48),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(openScreen));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(openDialog));
      await tester.pumpAndSettle();
    }

    for (final (name, button, answer) in [
      ('confirm', ConfirmationDialogKeys.confirmButton, true),
      ('cancel', ConfirmationDialogKeys.cancelButton, null),
    ]) {
      testWidgets('a second tap on $name leaves the screen under it open', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpDialog(tester);
        final node = tester.getSemantics(find.byKey(button)).id;

        // A screen reader can activate the button again before the next
        // frame; a second touch cannot.
        for (int activation = 0; activation < 2; activation++) {
          tester.binding.renderViews.first.owner?.semanticsOwner?.performAction(
            node,
            SemanticsAction.tap,
          );
        }
        await tester.pumpAndSettle();

        expect(find.byKey(screenUnder), findsOneWidget);
        expect(answers, [answer]);
        semantics.dispose();
      });
    }

    testWidgets('a short explanation starts where the title does', (
      tester,
    ) async {
      await pumpDialog(tester);

      expect(
        tester.getTopRight(find.byKey(ConfirmationDialogKeys.explanation)).dx,
        tester.getTopRight(find.byKey(ConfirmationDialogKeys.title)).dx,
      );
    });

    testWidgets('a long explanation with large letters scrolls', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpDialog(tester, explanation: 'القانون بيقف. ' * 40);

      final explanationText = find.byKey(ConfirmationDialogKeys.explanation);
      final top = tester.getTopLeft(explanationText).dy;
      await tester.drag(
        find.byKey(ConfirmationDialogKeys.title),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(explanationText).dy, lessThan(top));
    });

    testWidgets('with its own confirm, cancelling answers null to a caller '
        'of any type', (tester) async {
      const field = ValueKey(#field);
      final given = <int?>[];
      await tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: Builder(
            builder: (context) => TextButton(
              key: openDialog,
              onPressed: () async => given.add(
                await showDialog<int>(
                  context: context,
                  builder: (context) => ConfirmationDialog(
                    title: 'ترفض التعديل؟',
                    confirmLabel: 'ارفض',
                    field: const SizedBox.square(key: field, dimension: 48),
                    onConfirm: () => context.popIfCurrent(1),
                  ),
                ),
              ),
              child: const SizedBox.square(dimension: 48),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(openDialog));
      await tester.pumpAndSettle();
      expect(find.byKey(field), findsOneWidget);

      await tester.tap(find.byKey(ConfirmationDialogKeys.cancelButton));
      await tester.pumpAndSettle();

      expect(given, [null]);
    });
  });
}
