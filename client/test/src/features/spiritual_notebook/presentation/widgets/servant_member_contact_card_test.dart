import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_contact_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

/// A member's dates and phone on his page: in a right-to-left line a date
/// or a phone keeps its order and its «+» in front.
void main() {
  const lastCommunion = '2026-11-15';
  const lastConfession = '2026-10-30';
  const birthDate = '2008-03-15';
  const fatherPhone = '+201001234567';

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  Future<void> pumpCard(WidgetTester tester) => SpiritualNotebookTestApp.pump(
    tester,
    ServantMemberContactCard(
      lastCommunion: lastCommunion,
      lastConfession: lastConfession,
      birthDate: birthDate,
      phone: fatherPhone,
      onCall: (_) {},
    ),
  );

  group('ServantMemberContactCard', () {
    testWidgets('his last communion, last confession and birth date read '
        'left to right in Arabic-Indic digits', (tester) async {
      await pumpCard(tester);

      expect(
        [
          textOf(tester, ServantMemberContactCardKeys.lastCommunion),
          textOf(tester, ServantMemberContactCardKeys.lastConfession),
          textOf(tester, ServantMemberContactCardKeys.birthDate),
        ],
        [
          lastCommunion.leftToRightDate,
          lastConfession.leftToRightDate,
          birthDate.leftToRightDate,
        ],
      );
    });

    testWidgets('his phone reads left to right with its «+» in front', (
      tester,
    ) async {
      await pumpCard(tester);

      expect(
        textOf(tester, ServantMemberContactCardKeys.phone),
        fatherPhone.leftToRightWithArabicDigits,
      );
    });
  });
}
