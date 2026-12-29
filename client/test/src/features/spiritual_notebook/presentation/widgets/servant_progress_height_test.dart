import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_link_request_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

/// A button keeps its size when its spinner appears, on a narrow phone with
/// large text too.
void main() {
  const request = ServantRequestsFixtures.pendingLink;

  testWidgets('the decision buttons keep their size at 320 dp and twice the '
      'text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> pumpCard({required bool isBusy}) =>
        SpiritualNotebookTestApp.pump(
          tester,
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 1400),
              textScaler: TextScaler.linear(2),
              disableAnimations: true,
            ),
            child: SingleChildScrollView(
              child: ServantLinkRequestCard(
                request: request,
                className: ServantRequestsFixtures.firstClass.name,
                isSubmitting: isBusy,
                isApproving: isBusy,
                isRejecting: isBusy,
                onApprove: () {},
                onReject: () {},
              ),
            ),
          ),
        );

    final buttons = [
      find.byKey(ServantLinkRequestCardKeys.approveFor(request.id)),
      find.byKey(ServantLinkRequestCardKeys.rejectFor(request.id)),
    ];
    await pumpCard(isBusy: false);
    final idle = [for (final button in buttons) tester.getSize(button)];
    // The card's header overflows at this size with or without a spinner.
    tester.takeException();

    await pumpCard(isBusy: true);
    await tester.pump();

    expect([for (final button in buttons) tester.getSize(button)], idle);
    expect(
      find.byKey(
        ServantLinkRequestCardKeys.approveProgressFor(request.id),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
