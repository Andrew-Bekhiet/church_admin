import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/pass_progress.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';

void main() {
  final passSizesInWords = <int, String>{
    1: 'من ${1.inArabicDigits} لديه رقم',
    2: 'من ${2.inArabicDigits} لديهما رقم',
    3: 'من ${3.inArabicDigits} لديهم رقم',
    10: 'من ${10.inArabicDigits} لديهم رقم',
    11: 'من ${11.inArabicDigits} لديهم رقم',
    100: 'من ${100.inArabicDigits} لديهم رقم',
  };

  for (final MapEntry(key: passSize, value: expectedWords)
      in passSizesInWords.entries) {
    testWidgets('a pass of $passSize agrees with its size in Arabic', (
      tester,
    ) async {
      final recipients = [
        for (int index = 0; index < passSize; index++)
          Recipient(
            person: Person(id: 'p$index', name: 'مخدوم $index'),
            ownContacts: [PhoneContact(id: 'c$index', phone: '0100$index')],
            familyContacts: const [],
            selectedPhone: PhoneContact(id: 'c$index', phone: '0100$index'),
          ),
      ];

      await tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: PassProgress(
            state: MessageRunSending(
              recipients: recipients,
              passIndices: [
                for (int index = 0; index < passSize; index++) index,
              ],
              currentIndex: 0,
              opensNextChatOnReturn: false,
              canUseFallbackChannel: false,
            ),
          ),
        ),
      );

      expect(
        tester.widget<Text>(find.byKey(PassProgressKeys.passSize)).data,
        expectedWords,
      );
    });
  }
}
