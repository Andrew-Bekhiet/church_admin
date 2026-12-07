import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

void main() {
  group('ServantEditRequestsList', () {
    const secondClass = ServantRequestsFixtures.secondClass;
    const firstEdit = ServantRequestsFixtures.firstEdit;

    Future<void> pumpList(
      WidgetTester tester,
      List<CohortRequest<EditRequest>> requests, {
      Map<String, ResolvedPersonInfo> directory = const {},
    }) => SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ServantEditRequestsList(
          requests: requests,
          directory: directory,
          isSubmitting: false,
          onApprove: (_) {},
          onReject: (_) {},
        ),
      ),
    );

    testWidgets('no edit request shows the empty state', (tester) async {
      await pumpList(tester, const []);

      expect(find.byKey(ServantEditRequestsListKeys.empty), findsOneWidget);
    });

    testWidgets('each request shows the class it waits in', (tester) async {
      await pumpList(tester, const [
        CohortRequest(cohort: secondClass, request: firstEdit),
      ]);

      expect(
        tester
            .widget<Text>(
              find.byKey(ServantEditRequestCardKeys.classNameFor(firstEdit.id)),
            )
            .data,
        secondClass.name,
      );
    });

    testWidgets('a phone edit shows the number Church Admin holds as the '
        "current one, as the Core keeps none of Church Admin's numbers", (
      tester,
    ) async {
      const heldPhone = '01211111111';
      final record = ResolvedPersonInfo(
        personRef: firstEdit.personRef,
        displayName: firstEdit.displayName,
        phone: heldPhone,
      );
      await pumpList(
        tester,
        const [CohortRequest(cohort: secondClass, request: firstEdit)],
        directory: {firstEdit.personRef: record},
      );

      final current = tester.widget<Text>(
        find.byKey(
          ServantEditRequestCardKeys.currentFor(
            firstEdit.id,
            EditRequestField.phone,
          ),
        ),
      );
      expect(current.data, contains(heldPhone.leftToRightWithArabicDigits));
      expect(current.data, contains(EditRequestField.phone.label));
    });
  });
}
