import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/service_edit/service_edit_intent.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../utils.dart';
import '../../../../entity_kit/presentation/screens/edit_object/edit_object_screen_harness.dart';

void main() {
  late EditObjectScreenHarness harness;

  setUp(() {
    harness = EditObjectScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('renaming a service without study years saves without adding '
      'them and goes back', (tester) async {
    await harness.open(
      tester,
      const EditServiceRoute(
        intent: UpdateService(
          service: Service(id: 's', name: 'خدمة قديمة'),
        ),
      ),
    );

    await tester.enterText(harness.nameField, 'خدمة جديدة');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    final saved = harness.servicesDAO.updates.single.editedObject;
    expect(
      (saved.name, saved.studyYearFrom, saved.studyYearTo),
      (
        'خدمة جديدة',
        null,
        null,
      ),
    );
    expect(harness.routeStack, [const HomeScreenRoute()]);
  });

  testWidgets('a new service is created with the default meeting it offers', (
    tester,
  ) async {
    await harness.open(tester, const EditServiceRoute());

    await tester.enterText(harness.nameField, 'خدمة ابتدائي');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.meetingsDAO.createdMeetings.single.name, 'اجتماع ابتدائي');
  });
}
