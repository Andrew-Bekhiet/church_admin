import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_app_bar.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_kodas_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_overflow_menu.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_search_bar.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_sorting_menu_item.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';

import 'record_attendance_screen_harness.dart';

void main() {
  const meeting = RecordAttendanceScreenHarness.meeting;
  const query = 'مين';

  late RecordAttendanceScreenHarness screen;

  Finder searchField() => find.descendant(
    of: find.byType(AttendanceSearchBar),
    matching: find.byType(TextField),
  );

  TextSelection? searchSelection(WidgetTester tester) =>
      tester.widget<TextField>(searchField()).controller?.selection;

  Future<void> openScreenAndSearch(WidgetTester tester) async {
    await screen.openScreenOf(tester, meeting);

    await tester.enterText(searchField(), query);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  setUpAll(RecordAttendanceScreenHarness.registerFallbacks);

  setUp(() => screen = RecordAttendanceScreenHarness()..provideServices());

  tearDown(defaultTearDown);

  testWidgets(
    'marking a person present selects the whole search text so the next '
    'name types over it',
    (tester) async {
      await openScreenAndSearch(tester);

      await tester.tap(find.byType(AttendancePersonCard));
      await tester.pump();

      expect(
        searchSelection(tester),
        const TextSelection(baseOffset: 0, extentOffset: query.length),
      );
    },
  );

  testWidgets(
    'recording communion selects the whole search text so the next name '
    'types over it',
    (tester) async {
      await openScreenAndSearch(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(AttendanceKodasToggle),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pump();

      expect(
        searchSelection(tester),
        const TextSelection(baseOffset: 0, extentOffset: query.length),
      );
    },
  );

  for (final (description, permissions, adminOn, expectation) in [
    (
      'may record the persons of a meeting is offered to change',
      {UserPermission.readAllData, UserPermission.recordAllAttendance},
      null,
      findsOneWidget,
    ),
    (
      'may only view a meeting is not offered to change',
      {UserPermission.readAllData},
      null,
      findsNothing,
    ),
    (
      'records one study year of the meeting is not offered to change',
      <UserPermission>{},
      AdminOnData(
        permissionId: 'assignment-1',
        service: const Service(id: 'service-1', name: 'خدمة ابتدائي'),
        serviceStudyYearData: StudyYear(order: 4, name: 'رابعة ابتدائي'),
        serviceAllowRecordAttendance: true,
      ),
      findsNothing,
    ),
  ]) {
    testWidgets(
      'a servant who $description whether communion is recorded beside '
      'attendance',
      (tester) async {
        screen.signInWith(permissions, adminOn: adminOn);
        await screen.openScreenOf(tester, meeting);

        await tester.tap(find.byKey(AttendanceAppBarKeys.overflowMenu));
        await tester.pumpAndSettle();

        expect(
          find.byType(AttendanceSortingMenuItem<AttendanceSortingByName>),
          findsOneWidget,
        );
        expect(
          find.byKey(AttendanceOverflowMenuKeys.communionSetting),
          expectation,
        );
      },
    );
  }
}
