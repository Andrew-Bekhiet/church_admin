import 'dart:ui';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../material_ui_test_app.dart';

void main() {
  group('ConfirmationDialog', () {
    const screenUnder = ValueKey('screen under the dialog');
    const openDialog = ValueKey('open the dialog');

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
              key: openDialog,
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
      await tester.tap(find.byKey(openDialog));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(openDialog));
      await tester.pumpAndSettle();
    }

    for (final (name, button, answer) in [
      ('confirm', ConfirmationDialogKeys.confirmButton, true),
      ('cancel', ConfirmationDialogKeys.cancelButton, false),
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

    testWidgets('confirming a form gives its answer, and no answer keeps the '
        'dialog open', (tester) async {
      const field = ValueKey('the field');
      final given = <Object?>[];
      Object? next;
      await tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: Builder(
            builder: (context) => TextButton(
              key: openDialog,
              onPressed: () async => given.add(
                await showDialog<Object>(
                  context: context,
                  builder: (context) => ConfirmationDialog(
                    title: 'ترفض التعديل؟',
                    confirmLabel: 'ارفض',
                    form: (
                      const SizedBox.square(key: field, dimension: 48),
                      () async => next,
                    ),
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

      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.pumpAndSettle();

      expect(find.byKey(field), findsOneWidget);
      expect(given, isEmpty);

      next = 'السبب';
      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.tap(
        find.byKey(ConfirmationDialogKeys.confirmButton),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(given, ['السبب']);
      expect(find.byKey(openDialog), findsOneWidget);
    });
  });
}
