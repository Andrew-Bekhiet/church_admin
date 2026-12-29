import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_edit_request_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_invite_link_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_joined_by_link_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_link_request_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

void main() {
  const className = 'ثالثة ثانوي بنين';
  const pending = ServantRequestsFixtures.pendingLink;
  const edit = ServantRequestsFixtures.firstEdit;
  const joined = ServantRequestsFixtures.joinedLink;

  Future<void> pumpCards(WidgetTester tester, ThemeData theme) {
    tester.view
      ..physicalSize = const Size(400, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    return SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: Column(
          children: [
            ServantLinkRequestCard(
              request: pending,
              className: className,
              isSubmitting: false,
              onApprove: () {},
              onReject: () {},
            ),
            ServantEditRequestCard(
              request: edit,
              className: className,
              isSubmitting: false,
              onApprove: () {},
              onReject: () {},
            ),
            ServantJoinedByLinkCard(
              request: joined,
              className: className,
              when: 'من ٥ دقايق',
              isSubmitting: false,
              onKeep: () {},
              onRemove: () {},
            ),
            ServantInviteLinkCard(
              className: className,
              link: 'https://app.example.org/c/invite-token-2026',
              expiresText: 'صالح لحد ١٥ ديسمبر',
              onCopy: () {},
              onShare: () {},
            ),
          ],
        ),
      ),
      theme: theme,
    );
  }

  /// The card a request or the invite is drawn on.
  Finder cardOf(Type widget) => find
      .descendant(of: find.byType(widget), matching: find.byType(Card))
      .first;

  Color colorOfCard(WidgetTester tester, Finder card) =>
      tester.widget<Card>(card).color ??
      CardTheme.of(tester.element(card)).color ??
      ColorScheme.of(tester.element(card)).surfaceContainerLow;

  for (final dark in [false, true]) {
    final themeName = dark ? 'dark' : 'light';
    final theme = NotebookContrast.appTheme(dark: dark);

    testWidgets('every request and invite card is the light card '
        '($themeName)', (tester) async {
      await pumpCards(tester, theme);

      expect(
        [
          for (final widget in [
            ServantLinkRequestCard,
            ServantEditRequestCard,
            ServantJoinedByLinkCard,
            ServantInviteLinkCard,
          ])
            colorOfCard(tester, cardOf(widget)),
        ],
        everyElement(theme.colorScheme.surfaceContainerLowest),
      );
    });

    testWidgets('«ارفض», «شيله من الفصل» and «نسخ» read and show their '
        'outline on their card ($themeName)', (tester) async {
      await pumpCards(tester, theme);

      for (final (widget, button) in [
        (
          ServantLinkRequestCard,
          ServantLinkRequestCardKeys.rejectFor(pending.id),
        ),
        (ServantEditRequestCard, ServantEditRequestCardKeys.rejectFor(edit.id)),
        (
          ServantJoinedByLinkCard,
          ServantJoinedByLinkCardKeys.removeButtonFor(joined.id),
        ),
        (ServantInviteLinkCard, ServantInviteLinkCardKeys.copyButton),
      ]) {
        final card = colorOfCard(tester, cardOf(widget));
        final buttonFinder = find.byKey(button);
        final label = NotebookContrast.textColorOf(
          tester,
          find.descendant(of: buttonFinder, matching: find.byType(Text)).first,
        );
        final outline =
            (tester.widget<OutlinedButton>(buttonFinder).style?.side ??
                    OutlinedButtonTheme.of(
                      tester.element(buttonFinder),
                    ).style?.side)
                ?.resolve(const {})
                ?.color ??
            theme.colorScheme.outlineVariant;

        expect(
          label.contrastAgainst(card),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          reason: '$button label',
        );
        expect(
          outline.contrastAgainst(card),
          greaterThanOrEqualTo(NotebookContrast.forGraphics),
          reason: '$button outline',
        );
      }
    });

    testWidgets("a joiner's initial shows on his card ($themeName)", (
      tester,
    ) async {
      await pumpCards(tester, theme);

      final avatarFinder = find.descendant(
        of: find.byType(ServantJoinedByLinkCard),
        matching: find.byType(CircleAvatar),
      );
      final avatar = tester.widget<CircleAvatar>(avatarFinder);
      final circle =
          avatar.backgroundColor ?? theme.colorScheme.primaryContainer;
      final initial = NotebookContrast.textColorOf(
        tester,
        find.descendant(of: avatarFinder, matching: find.byType(Text)),
      );

      expect(
        circle.contrastAgainst(
          colorOfCard(tester, cardOf(ServantJoinedByLinkCard)),
        ),
        greaterThanOrEqualTo(NotebookContrast.forGraphics),
      );
      expect(
        initial.contrastAgainst(circle),
        greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
      );
    });

    testWidgets('the grey lines of the request and invite cards read on them '
        '($themeName)', (tester) async {
      await pumpCards(tester, theme);

      for (final (widget, line) in [
        (
          ServantLinkRequestCard,
          ServantLinkRequestCardKeys.classNameFor(pending.id),
        ),
        (
          ServantEditRequestCard,
          ServantEditRequestCardKeys.classNameFor(edit.id),
        ),
        for (final key in [
          ServantJoinedByLinkCardKeys.whenFor(joined.id),
          ServantJoinedByLinkCardKeys.classNameFor(joined.id),
          ServantJoinedByLinkCardKeys.noteFor(joined.id),
        ])
          (ServantJoinedByLinkCard, key),
        (ServantInviteLinkCard, ServantInviteLinkCardKeys.className),
        (ServantInviteLinkCard, ServantInviteLinkCardKeys.expiresText),
      ]) {
        expect(
          NotebookContrast.textColorOf(
            tester,
            find.byKey(line),
          ).contrastAgainst(colorOfCard(tester, cardOf(widget))),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          reason: '$line',
        );
      }
    });
  }
}
