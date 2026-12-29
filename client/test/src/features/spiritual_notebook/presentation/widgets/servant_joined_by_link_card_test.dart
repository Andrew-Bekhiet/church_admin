import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/link_request_written_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_joined_by_link_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

void main() {
  const request = ServantRequestsFixtures.joinedLink;
  const className = 'ثالثة ثانوي بنين';
  const whenText = 'من ٥ دقايق';

  group('ServantJoinedByLinkCard', () {
    Future<void> pumpCard(
      WidgetTester tester, {
      LinkRequest joined = request,
      bool isSubmitting = false,
      ServantJoinedByLinkAction? busyAction,
      VoidCallback? onKeep,
      VoidCallback? onRemove,
    }) => SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ServantJoinedByLinkCard(
          request: joined,
          className: className,
          when: whenText,
          isSubmitting: isSubmitting,
          busyAction: busyAction,
          onKeep: onKeep ?? () {},
          onRemove: onRemove ?? () {},
        ),
      ),
    );

    String? textOf(WidgetTester tester, Key key) =>
        tester.widget<Text>(find.byKey(key)).data;

    testWidgets('shows the title, person details, relative time, and note', (
      tester,
    ) async {
      await pumpCard(tester);

      expect(
        textOf(tester, ServantJoinedByLinkCardKeys.titleFor(request.id)),
        'دخل من لينك الفصل',
      );
      expect(
        textOf(tester, ServantJoinedByLinkCardKeys.personNameFor(request.id)),
        request.typedName,
      );
      expect(
        textOf(tester, ServantJoinedByLinkCardKeys.classNameFor(request.id)),
        className,
      );
      expect(
        textOf(tester, ServantJoinedByLinkCardKeys.whenFor(request.id)),
        whenText,
      );
      expect(
        textOf(tester, ServantJoinedByLinkCardKeys.noteFor(request.id)),
        'اتضاف للفصل على طول، راجعه',
      );
    });

    testWidgets('shows what he wrote when he joined', (tester) async {
      await pumpCard(tester);

      expect(
        textOf(tester, ServantJoinedByLinkCardKeys.detailFor(request.id)),
        request.written?.summaryIn(t),
      );
    });

    testWidgets('a new profile the Core made is tagged as not in the class '
        'data', (tester) async {
      await pumpCard(tester);

      expect(
        textOf(tester, ServantJoinedByLinkCardKeys.tagFor(request.id)),
        'مش في بيانات الفصل',
      );
    });

    testWidgets('a person Church Admin holds is tagged as in the class data', (
      tester,
    ) async {
      const matched = ServantRequestsFixtures.joinedMatchedLink;
      await pumpCard(tester, joined: matched);

      expect(
        textOf(tester, ServantJoinedByLinkCardKeys.tagFor(matched.id)),
        'موجود في بيانات الفصل',
      );
    });

    testWidgets('tapping keep fires onKeep and tapping remove fires onRemove', (
      tester,
    ) async {
      bool kept = false;
      bool removed = false;
      await pumpCard(
        tester,
        onKeep: () => kept = true,
        onRemove: () => removed = true,
      );

      final keepFinder = find.byKey(
        ServantJoinedByLinkCardKeys.keepButtonFor(request.id),
      );
      final removeFinder = find.byKey(
        ServantJoinedByLinkCardKeys.removeButtonFor(request.id),
      );

      expect(tester.getSize(keepFinder).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(removeFinder).height, greaterThanOrEqualTo(48));

      final removeButton = tester.widget<OutlinedButton>(removeFinder);
      final colorScheme = ColorScheme.of(tester.element(removeFinder));
      expect(
        removeButton.style?.foregroundColor?.resolve({}),
        colorScheme.error,
      );

      await tester.tap(keepFinder);
      await tester.pump();
      expect(kept, isTrue);
      expect(removed, isFalse);

      await tester.tap(removeFinder);
      await tester.pump();
      expect(removed, isTrue);
    });

    testWidgets('while another decision is on its way, neither button '
        'decides', (tester) async {
      bool kept = false;
      bool removed = false;
      await pumpCard(
        tester,
        isSubmitting: true,
        onKeep: () => kept = true,
        onRemove: () => removed = true,
      );

      await tester.tap(
        find.byKey(ServantJoinedByLinkCardKeys.keepButtonFor(request.id)),
      );
      await tester.tap(
        find.byKey(ServantJoinedByLinkCardKeys.removeButtonFor(request.id)),
      );
      await tester.pump();

      expect(kept, isFalse);
      expect(removed, isFalse);
    });

    testWidgets(
      'when busy keeping, disables both buttons and shows progress with semantic label only on keep',
      (tester) async {
        final handle = tester.ensureSemantics();
        bool kept = false;
        bool removed = false;
        await pumpCard(
          tester,
          busyAction: ServantJoinedByLinkAction.keep,
          onKeep: () => kept = true,
          onRemove: () => removed = true,
        );

        final keepProgressFinder = find.byKey(
          ServantJoinedByLinkCardKeys.keepProgressFor(request.id),
        );
        expect(keepProgressFinder, findsOneWidget);
        expect(
          tester
              .widget<CircularProgressIndicator>(keepProgressFinder)
              .semanticsLabel,
          'جاري التنفيذ',
        );
        expect(
          tester.getSemantics(keepProgressFinder).label,
          contains('جاري التنفيذ'),
        );
        expect(
          find.byKey(ServantJoinedByLinkCardKeys.removeProgressFor(request.id)),
          findsNothing,
        );

        await tester.tap(
          find.byKey(ServantJoinedByLinkCardKeys.keepButtonFor(request.id)),
        );
        await tester.tap(
          find.byKey(ServantJoinedByLinkCardKeys.removeButtonFor(request.id)),
        );
        await tester.pump();

        expect(kept, isFalse);
        expect(removed, isFalse);
        handle.dispose();
      },
    );

    testWidgets(
      'when busy removing, disables both buttons and shows progress with semantic label only on remove',
      (tester) async {
        final handle = tester.ensureSemantics();
        bool kept = false;
        bool removed = false;
        await pumpCard(
          tester,
          busyAction: ServantJoinedByLinkAction.remove,
          onKeep: () => kept = true,
          onRemove: () => removed = true,
        );

        final removeProgressFinder = find.byKey(
          ServantJoinedByLinkCardKeys.removeProgressFor(request.id),
        );
        expect(
          find.byKey(ServantJoinedByLinkCardKeys.keepProgressFor(request.id)),
          findsNothing,
        );
        expect(removeProgressFinder, findsOneWidget);
        expect(
          tester
              .widget<CircularProgressIndicator>(removeProgressFinder)
              .semanticsLabel,
          'جاري التنفيذ',
        );
        expect(
          tester.getSemantics(removeProgressFinder).label,
          contains('جاري التنفيذ'),
        );

        await tester.tap(
          find.byKey(ServantJoinedByLinkCardKeys.keepButtonFor(request.id)),
        );
        await tester.tap(
          find.byKey(ServantJoinedByLinkCardKeys.removeButtonFor(request.id)),
        );
        await tester.pump();

        expect(kept, isFalse);
        expect(removed, isFalse);
        handle.dispose();
      },
    );
  });
}
