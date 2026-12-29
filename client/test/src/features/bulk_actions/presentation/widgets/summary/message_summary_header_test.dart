import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/summary/message_summary_header.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';

void main() {
  const phone = PhoneContact(id: 'c1', phone: '01000000001');

  Recipient recipient(String name, RecipientStatus status) => Recipient.of(
    Person(id: name, name: name, contacts: const [phone]),
    status: status,
  );

  Recipient recipientWithoutPhone(String name) =>
      Recipient.of(Person(id: name, name: name));

  Future<String?> pumpSubtitle(
    WidgetTester tester,
    List<Recipient> recipients,
  ) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: MessageSummaryHeader(
          state: MessageRunPassEnded(
            recipients: recipients,
            opensNextChatOnReturn: false,
            canUseFallbackChannel: false,
          ),
          barStatuses: const [],
        ),
      ),
    );

    return tester
        .widget<Text>(find.byKey(MessageSummaryHeaderKeys.subtitle))
        .textSpan
        ?.toPlainText();
  }

  testWidgets('a stopped pass counts everyone not sent against everyone', (
    tester,
  ) async {
    final subtitle = await pumpSubtitle(tester, [
      recipient('مارك', RecipientStatus.sent),
      recipient('مينا', RecipientStatus.pending),
      recipientWithoutPhone('بيتر'),
    ]);

    expect(subtitle, contains('${2.inArabicDigits} من ${3.inArabicDigits}'));
  });

  testWidgets('a finished pass counts everyone not sent against everyone', (
    tester,
  ) async {
    final subtitle = await pumpSubtitle(tester, [
      recipient('مارك', RecipientStatus.sent),
      recipientWithoutPhone('بيتر'),
    ]);

    expect(subtitle, contains('${1.inArabicDigits} من ${2.inArabicDigits}'));
  });

  testWidgets('a finished pass that reached everyone shows no count', (
    tester,
  ) async {
    final subtitle = await pumpSubtitle(tester, [
      recipient('مارك', RecipientStatus.sent),
      recipient('مينا', RecipientStatus.sent),
    ]);

    expect(subtitle, isNot(contains(0.inArabicDigits)));
  });

  final unreachedClausesByRun = <String, (List<RecipientStatus>, String)>{
    'a stopped pass with one unreached': (
      [RecipientStatus.sent, RecipientStatus.pending],
      ' لم تُرسل له بعد — راجعه بالأسفل.',
    ),
    'a stopped pass with two unreached': (
      [RecipientStatus.pending, RecipientStatus.skipped],
      ' لم تُرسل لهما بعد — راجعهما بالأسفل.',
    ),
    'a stopped pass with three unreached': (
      [
        RecipientStatus.pending,
        RecipientStatus.skipped,
        RecipientStatus.notSent,
      ],
      ' لم تُرسل لهم بعد — راجعهم بالأسفل.',
    ),
    'a finished pass with one unreached': (
      [RecipientStatus.sent, RecipientStatus.skipped],
      ' لم تُرسل له — تابعه بالأسفل.',
    ),
    'a finished pass with two unreached': (
      [RecipientStatus.notSent, RecipientStatus.skipped],
      ' لم تُرسل لهما — تابعهما بالأسفل.',
    ),
    'a finished pass with three unreached': (
      [
        RecipientStatus.notSent,
        RecipientStatus.skipped,
        RecipientStatus.openFailed,
      ],
      ' لم تُرسل لهم — تابعهم بالأسفل.',
    ),
  };

  for (final MapEntry(key: run, value: (statuses, expectedClause))
      in unreachedClausesByRun.entries) {
    testWidgets('$run speaks of them in the matching number', (tester) async {
      final subtitle = await pumpSubtitle(tester, [
        for (final (index, status) in statuses.indexed)
          recipient('مخدوم ${index.inArabicDigits}', status),
      ]);

      expect(subtitle, endsWith(expectedClause));
    });
  }

  final phoneCountsByWithPhoneCount = <int, String>{
    1: '${1.inArabicDigits} لديه رقم',
    2: '${2.inArabicDigits} لديهما رقم',
    3: '${3.inArabicDigits} لديهم رقم',
    10: '${10.inArabicDigits} لديهم رقم',
    11: '${11.inArabicDigits} لديهم رقم',
    100: '${100.inArabicDigits} لديهم رقم',
  };

  for (final MapEntry(key: withPhoneCount, value: expectedStart)
      in phoneCountsByWithPhoneCount.entries) {
    testWidgets(
      'the phone counts agree in number with a count of $withPhoneCount',
      (tester) async {
        await pumpSubtitle(tester, [
          for (int index = 0; index < withPhoneCount; index++)
            recipient('مخدوم ${index.inArabicDigits}', RecipientStatus.sent),
        ]);

        expect(
          tester
              .widget<Text>(find.byKey(MessageSummaryHeaderKeys.phoneCounts))
              .data,
          startsWith(expectedStart),
        );
      },
    );
  }
}
