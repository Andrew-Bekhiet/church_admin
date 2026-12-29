import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_invite_link_card.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const className = 'ثالثة ثانوي بنين';
  const link = 'https://app.example.org/c/invite-token-2026';

  group('ServantInviteLinkCard', () {
    testWidgets(
      'shows title, class name and the QR image with semantics, not the link',
      (tester) async {
        final handle = tester.ensureSemantics();

        await SpiritualNotebookTestApp.pump(
          tester,
          SingleChildScrollView(
            child: ServantInviteLinkCard(
              className: className,
              link: link,
              onCopy: () {},
              onShare: () {},
            ),
          ),
        );

        expect(
          tester.widget<Text>(find.byKey(ServantInviteLinkCardKeys.title)).data,
          'لينك الدعوة',
        );
        expect(
          tester
              .widget<Text>(find.byKey(ServantInviteLinkCardKeys.className))
              .data,
          className,
        );
        expect(
          find.byKey(ServantInviteLinkCardKeys.expiresText),
          findsNothing,
        );

        final qrFinder = find.byKey(ServantInviteLinkCardKeys.qrCode);
        expect(tester.widget<QrImageView>(qrFinder), isA<QrImageView>());
        final qrSemantics = tester.getSemantics(qrFinder);
        expect(qrSemantics.label, 'رمز QR لدعوة $className');
        expect(qrSemantics, isSemantics(isImage: true));

        expect(
          [
            for (final paragraph in tester.renderObjectList<RenderParagraph>(
              find.descendant(
                of: find.byType(ServantInviteLinkCard),
                matching: find.byType(RichText),
              ),
            ))
              paragraph.text.toPlainText(),
            for (final field in tester.widgetList<EditableText>(
              find.descendant(
                of: find.byType(ServantInviteLinkCard),
                matching: find.byType(EditableText),
              ),
            ))
              field.controller.text,
          ],
          everyElement(isNot(contains(link))),
        );
        handle.dispose();
      },
    );

    testWidgets('shows expiry text when provided', (tester) async {
      const expiresText = 'صالح لحد ٦ يناير';

      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: ServantInviteLinkCard(
            className: className,
            link: link,
            expiresText: expiresText,
            onCopy: () {},
            onShare: () {},
          ),
        ),
      );

      expect(
        tester
            .widget<Text>(find.byKey(ServantInviteLinkCardKeys.expiresText))
            .data,
        expiresText,
      );
    });

    testWidgets('fires onCopy and onShare when their buttons are tapped', (
      tester,
    ) async {
      bool copied = false;
      bool shared = false;

      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: ServantInviteLinkCard(
            className: className,
            link: link,
            onCopy: () => copied = true,
            onShare: () => shared = true,
          ),
        ),
      );

      final copyFinder = find.byKey(ServantInviteLinkCardKeys.copyButton);
      final shareFinder = find.byKey(ServantInviteLinkCardKeys.shareButton);

      expect(tester.getSize(copyFinder).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(shareFinder).height, greaterThanOrEqualTo(48));

      await tester.tap(copyFinder);
      await tester.pump();
      expect(copied, isTrue);
      expect(shared, isFalse);

      await tester.tap(shareFinder);
      await tester.pump();
      expect(shared, isTrue);
    });
  });
}
