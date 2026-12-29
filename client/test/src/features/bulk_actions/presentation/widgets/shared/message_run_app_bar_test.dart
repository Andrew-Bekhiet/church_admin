import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_run_app_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';

void main() {
  final selectedCountsInWords = <int, String>{
    1: 'محدد واحد',
    2: 'محددان',
    3: '${3.inArabicDigits} محددين',
    10: '${10.inArabicDigits} محددين',
    11: '${11.inArabicDigits} محددًا',
    100: '${100.inArabicDigits} محدد',
  };

  for (final MapEntry(key: selectedCount, value: expectedWords)
      in selectedCountsInWords.entries) {
    testWidgets(
      'the app bar phrases a selected count of $selectedCount in Arabic',
      (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialUiTestApp.withThemeAndLocale(
            child: Scaffold(
              appBar: MessageRunAppBar(
                title: 'واتساب',
                selectedCount: selectedCount,
                onCancel: () {},
              ),
            ),
          ),
        );

        expect(
          tester
              .widget<Text>(find.byKey(MessageRunAppBarKeys.selectedCount))
              .data,
          expectedWords,
        );
      },
    );
  }
}
