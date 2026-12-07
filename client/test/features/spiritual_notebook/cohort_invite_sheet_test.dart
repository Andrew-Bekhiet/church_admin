import 'package:church_admin/church_admin.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  const cohortName = 'إعدادي بنين';
  const invite = CohortInvite(token: 'invite-token-2026-abc');

  group('CohortInvite.shareableOn', () {
    test('opens the makhdoum app join form on the link host', () {
      final link = Uri.parse(invite.shareableOn('app.example.org'));

      expect(link.scheme, 'https');
      expect(link.host, 'app.example.org');
      expect(link.pathSegments, ['c', invite.token]);
    });

    test('is the token alone when no link host is set', () {
      expect(invite.shareableOn(''), invite.token);
    });
  });

  group('CohortInviteSheet', () {
    testWidgets('the QR code is an image named after the class', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await pumpSpiritualNotebookApp(
        tester,
        const CohortInviteSheet(
          cohortName: cohortName,
          invite: invite,
          link: 'https://app.example.org/c/invite-token-2026-abc',
        ),
      );

      final semantics = tester.getSemantics(
        find.byKey(CohortInviteSheetKeys.qrCode),
      );
      expect(semantics.label, 'رمز QR لدعوة $cohortName');
      expect(semantics, isSemantics(isImage: true));
      handle.dispose();
    });

    testWidgets('copying puts the join link on the clipboard', (tester) async {
      const link = 'https://app.example.org/c/invite-token-2026-abc';
      final copied = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') copied.add(call.arguments);

          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await pumpSpiritualNotebookApp(
        tester,
        const CohortInviteSheet(
          cohortName: cohortName,
          invite: invite,
          link: link,
        ),
      );
      await tester.tap(find.byKey(CohortInviteSheetKeys.copyButton));
      await tester.pump();

      expect(copied, [
        {'text': link},
      ]);
    });
  });
}
