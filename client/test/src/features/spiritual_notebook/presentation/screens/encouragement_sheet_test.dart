import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/encouragement_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  /// Opens the sheet over an empty page drawn in [theme].
  Future<void> openSheet(WidgetTester tester, ThemeData theme) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const SizedBox.shrink(),
      theme: theme,
    );
    unawaited(
      EncouragementSheet.show(
        tester.element(find.byType(SizedBox)),
        title: 'تشجيع لـ مينا',
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The colour of the sheet itself, under its buttons.
  Color sheetColorOf(WidgetTester tester) =>
      tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(BottomSheet),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color ??
      ColorScheme.of(tester.element(find.byType(BottomSheet))).surface;

  group('EncouragementSheet', () {
    for (final dark in [false, true]) {
      final themeName = dark ? 'dark' : 'light';
      final theme = NotebookContrast.appTheme(dark: dark);

      testWidgets('its ready messages and «رجوع» read and show their outline '
          'on the sheet ($themeName)', (tester) async {
        await openSheet(tester, theme);
        final sheet = sheetColorOf(tester);

        for (final button in [
          for (final (index, _) in EncouragementSheet.presetIdeas.indexed)
            EncouragementSheetKeys.presetFor(index),
          EncouragementSheetKeys.backButton,
        ]) {
          final buttonFinder = find.byKey(button);
          final label = NotebookContrast.textColorOf(
            tester,
            find
                .descendant(of: buttonFinder, matching: find.byType(Text))
                .first,
          );
          final outline =
              (tester.widget<OutlinedButton>(buttonFinder).style?.side ??
                      OutlinedButtonTheme.of(
                        tester.element(buttonFinder),
                      ).style?.side)
                  ?.resolve(const {})
                  ?.color ??
              theme.colorScheme.outline;

          expect(
            label.contrastAgainst(sheet),
            greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
            reason: '$button label',
          );
          expect(
            outline.contrastAgainst(sheet),
            greaterThanOrEqualTo(NotebookContrast.forGraphics),
            reason: '$button outline',
          );
        }
      });
    }
  });
}
