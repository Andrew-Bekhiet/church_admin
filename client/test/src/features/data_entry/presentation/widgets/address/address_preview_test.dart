import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/address/address_preview.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../material_ui_test_app.dart';
import '../../../../../shown_texts.dart';

void main() {
  group(
    'AddressPreview =>',
    () {
      testWidgets(
        'shows the text composed from the entered parts, not the server text',
        (tester) async {
          await tester.pumpWidget(
            MaterialUiTestApp.withThemeAndLocale(
              child: const AddressPreview(
                address: Address(
                  houseCode: '12',
                  fullAddressText: 'عنوان قديم من الخادم',
                ),
              ),
            ),
          );

          expect(
            tester.textIn(find.byKey(AddressPreviewKeys.composedText)),
            '12',
          );
          expect(
            tester.textsIn(find.byType(AddressPreview)),
            isNot(contains('عنوان قديم من الخادم')),
          );
        },
      );
    },
  );
}
