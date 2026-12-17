import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantRuleHeader', () {
    for (final dark in [false, true]) {
      testWidgets(
        'every line of the card reads on it (${dark ? 'dark' : 'light'})',
        (tester) async {
          await SpiritualNotebookTestApp.pump(
            tester,
            const ServantRuleHeader(
              displayName: 'مينا فوزي',
              rule: RuleView(
                source: RuleSource.program,
                setByKind: 'program',
                weekdays: [],
                offeredItems: [],
              ),
              ownRule: true,
            ),
            theme: NotebookContrast.appTheme(dark: dark),
          );

          for (final line in [
            ServantRuleHeaderKeys.name,
            ServantRuleHeaderKeys.source,
            ServantRuleHeaderKeys.setBy,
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
