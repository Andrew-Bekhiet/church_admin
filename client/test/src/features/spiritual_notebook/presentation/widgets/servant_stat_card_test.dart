import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantStatCard', () {
    for (final dark in [false, true]) {
      testWidgets(
        'its figure and label read on the card (${dark ? 'dark' : 'light'})',
        (tester) async {
          await SpiritualNotebookTestApp.pump(
            tester,
            ServantStatCard(value: 12.inArabicDigits, label: 'سلسلة الأيام'),
            theme: NotebookContrast.appTheme(dark: dark),
          );

          for (final line in [
            ServantStatCardKeys.value,
            ServantStatCardKeys.label,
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
