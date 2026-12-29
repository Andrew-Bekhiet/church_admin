import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';
import '../../support/pump_spiritual_notebook.dart';

/// The spinner of a button has no more room than the button's padding, which
/// is narrow on a text button and narrower still with large text.
void main() {
  const progressKey = ValueKey(#progress);
  const label = 'المزيد';

  for (final textScale in [1.0, 2.0]) {
    for (final (kind, build) in [
      (
        'text',
        (Widget child) => TextButton(onPressed: null, child: child),
      ),
      (
        'filled',
        (Widget child) => FilledButton(onPressed: null, child: child),
      ),
    ]) {
      testWidgets('the spinner of a $kind button stays inside it, off its '
          'words, with text at $textScale', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        Future<Size> pump({required bool isInProgress}) async {
          await SpiritualNotebookTestApp.pump(
            tester,
            Scaffold(
              body: Center(
                child: build(
                  ServantProgressButtonLabel.keepingSize(
                    label: label,
                    isInProgress: isInProgress,
                    progressKey: progressKey,
                  ),
                ),
              ),
            ),
          );

          return tester.getSize(find.byWidgetPredicate(_isButton));
        }

        final atRest = await pump(isInProgress: false);
        final waiting = await pump(isInProgress: true);

        final face = tester.getRect(
          find
              .descendant(
                of: find.byWidgetPredicate(_isButton),
                matching: find.byType(Material),
              )
              .first,
        );
        final spinner = tester.getRect(find.byKey(progressKey));
        expect(waiting, atRest);
        expect(face.expandToInclude(spinner), face);
        // Gives its place to the spinner, and is still read out.
        final words = find.descendant(
          of: find.byWidgetPredicate(_isButton),
          matching: find.byType(Visibility),
        );
        final visibility = tester.widget<Visibility>(words);
        expect(tester.textIn(words), label);
        expect(visibility.visible, isFalse);
        expect(visibility.maintainSemantics, isTrue);
      });
    }
  }
}

bool _isButton(Widget widget) => widget is ButtonStyleButton;
