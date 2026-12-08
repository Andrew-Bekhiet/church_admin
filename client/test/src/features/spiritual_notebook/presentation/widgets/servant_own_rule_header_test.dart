import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantOwnRuleHeader', () {
    for (final dark in [false, true]) {
      testWidgets(
        'every line of the card reads on it (${dark ? 'dark' : 'light'})',
        (tester) async {
          await SpiritualNotebookTestApp.pump(
            tester,
            ServantOwnRuleHeader(
              displayName: 'مينا فوزي',
              sourceLabel: RuleSource.program.label,
              setByLine: 'من البرنامج',
            ),
            theme: NotebookContrast.appTheme(dark: dark),
          );

          for (final line in [
            ServantOwnRuleScreenKeys.name,
            ServantOwnRuleScreenKeys.source,
            ServantOwnRuleScreenKeys.setBy,
          ]) {
            final text = find.byKey(line);
            expect(
              NotebookContrast.textColorOf(
                tester,
                text,
              ).contrastAgainst(NotebookContrast.surfaceUnder(tester, text)),
              greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
              reason: '$line',
            );
          }
        },
      );
    }
  });
}
