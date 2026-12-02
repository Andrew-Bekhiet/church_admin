import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  const cohortName = 'إعدادي بنين';
  const invite = CohortInvite(token: 'invite-token-2026-abc');

  group('CohortInviteSheet', () {
    testWidgets('renders QR code for invite token with image semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await pumpSpiritualNotebookApp(
        tester,
        const CohortInviteSheet(cohortName: cohortName, invite: invite),
      );

      final qrFinder = find.byKey(CohortInviteSheetKeys.qrCode);
      expect(qrFinder, findsOneWidget);

      final qrWidget = tester.widget<QrImageView>(qrFinder);
      expect(qrWidget.backgroundColor, const Color(0xFFFFFFFF));

      final semantics = tester.getSemantics(qrFinder);
      expect(semantics.label, 'رمز QR لدعوة $cohortName');
      expect(semantics, isSemantics(isImage: true));

      handle.dispose();
    });

    testWidgets(
      'displays token and action buttons cleanly in light theme',
      (tester) async {
        await pumpSpiritualNotebookApp(
          tester,
          const CohortInviteSheet(cohortName: cohortName, invite: invite),
        );

        final tokenWidget = tester.widget<SelectableText>(
          find.byKey(CohortInviteSheetKeys.tokenDisplay),
        );
        expect(tokenWidget.data, invite.token);
        expect(find.byKey(CohortInviteSheetKeys.shareButton), findsOneWidget);
        expect(find.byKey(CohortInviteSheetKeys.copyButton), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'displays QR code, token, and action buttons cleanly in dark theme',
      (tester) async {
        await pumpSpiritualNotebookApp(
          tester,
          const CohortInviteSheet(cohortName: cohortName, invite: invite),
          brightness: Brightness.dark,
        );

        final qrFinder = find.byKey(CohortInviteSheetKeys.qrCode);
        expect(qrFinder, findsOneWidget);

        final qrWidget = tester.widget<QrImageView>(qrFinder);
        expect(qrWidget.backgroundColor, const Color(0xFFFFFFFF));

        final tokenWidget = tester.widget<SelectableText>(
          find.byKey(CohortInviteSheetKeys.tokenDisplay),
        );
        expect(tokenWidget.data, invite.token);
        expect(find.byKey(CohortInviteSheetKeys.shareButton), findsOneWidget);
        expect(find.byKey(CohortInviteSheetKeys.copyButton), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
