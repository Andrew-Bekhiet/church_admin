import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils.dart';
import '../../../data_entry/presentation/screens/edit_object/edit_object_screen_harness.dart';

void main() {
  const primary = Service(id: 'primary', name: 'خدمة ابتدائي');
  const sundaySchool = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: primary,
    serviceId: 'primary',
  );
  const createInPrimary = EditMeetingRoute(
    intent: CreateMeetingInService(service: primary),
  );
  const editSundaySchool = EditMeetingRoute(
    intent: UpdateMeeting(meeting: sundaySchool),
  );

  late EditObjectScreenHarness harness;

  setUp(() {
    harness = EditObjectScreenHarness()
      ..currentUser = const User(
        uid: 'user-1',
        name: 'خادم',
        permissions: PermissionsSet.fromSet({
          UserPermission.readAllData,
          UserPermission.recordAllAttendance,
        }),
      )
      ..install();
  });
  tearDown(defaultTearDown);

  testWidgets('a new meeting opens its own page once saved', (tester) async {
    await harness.open(tester, createInPrimary);

    await tester.enterText(find.byKey(EditMeetingFieldsKeys.name), 'اجتماع');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    final created = harness.meetingsDAO.createdMeetings.single;
    expect(harness.routeStack, [
      const HomeScreenRoute(),
      ViewMeetingRoute(id: created.id, meeting: created),
    ]);
  });

  testWidgets('saving an edited meeting returns to the page below', (
    tester,
  ) async {
    await harness.open(tester, editSundaySchool, withPageBelow: true);

    await tester.enterText(find.byKey(EditMeetingFieldsKeys.name), 'اجتماع');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.meetingsDAO.updatedMeetings.single.name, 'اجتماع');
    expect(harness.routeStack.last, const SettingsRoute());
  });

  testWidgets('a meeting without a name is not saved and stays open', (
    tester,
  ) async {
    await harness.open(tester, createInPrimary);

    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.meetingsDAO.createdMeetings, isEmpty);
    expect(harness.routeStack.last, createInPrimary);
  });

  testWidgets('a failed save is explained and keeps the form open', (
    tester,
  ) async {
    harness.meetingsDAO.updatesFindNothing = true;
    await harness.open(tester, editSundaySchool);

    await tester.enterText(find.byKey(EditMeetingFieldsKeys.name), 'اجتماع');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.byType(CAErrorDialog), findsOneWidget);
    expect(harness.routeStack.last, editSundaySchool);
  });

  testWidgets('leaving with unsaved changes asks before discarding them', (
    tester,
  ) async {
    await harness.open(tester, editSundaySchool);
    await tester.enterText(find.byKey(EditMeetingFieldsKeys.name), 'اجتماع');

    await harness.pressBack(tester);
    expect(harness.routeStack.last, editSundaySchool);

    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();
    expect(harness.routeStack.last, const HomeScreenRoute());
  });

  testWidgets('study year and gender are offered for a new meeting of a '
      'service', (tester) async {
    await harness.open(tester, createInPrimary);

    expect(find.byKey(EditMeetingFieldsKeys.studyYear), findsOneWidget);
    expect(find.byKey(EditMeetingFieldsKeys.gender), findsOneWidget);
  });

  testWidgets('study year and gender are not offered for an existing meeting', (
    tester,
  ) async {
    await harness.open(tester, editSundaySchool);

    expect(find.byKey(EditMeetingFieldsKeys.name), findsOneWidget);
    expect(find.byKey(EditMeetingFieldsKeys.studyYear), findsNothing);
    expect(find.byKey(EditMeetingFieldsKeys.gender), findsNothing);
  });
}
