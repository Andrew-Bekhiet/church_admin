import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_app_bar.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_audience_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_date_chip.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_overflow_menu.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/record_attendance_screen_harness.dart';

void main() {
  const meeting = Meeting(
    id: 'meeting-1',
    name: 'اجتماع',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );
  final mina = Person(id: 'mina', name: 'مينا');
  late RecordAttendanceScreenHarness harness;

  setUpAll(RecordAttendanceScreenHarness.prepareSuite);

  setUp(() => harness = RecordAttendanceScreenHarness());

  testWidgets('a servant who may export the attendance opens the export of '
      'the day and the people on the screen', (tester) async {
    harness.install(
      permissions: {
        ...RecordAttendanceScreenHarness.recorderPermissions,
        UserPermission.recordAllServantsAttendance,
        UserPermission.exportAllAttendance,
      },
      roster: [mina],
    );
    final meetingOfEveryone = meeting.copyWith(
      audience: MeetingAudience.personsAndServants,
    );
    final chosenDay = DateTime(2026, 2, 13);
    await harness.open(tester, meetingOfEveryone);

    tester
        .widget<AttendanceDateChip>(find.byKey(AttendanceAppBarKeys.dateChip))
        .onDateSelected(chosenDay);
    tester
        .widget<AttendanceAudienceToggle>(
          find.byKey(AttendanceAppBarKeys.audienceToggle),
        )
        .onToggle();
    await tester.pumpAndSettle();
    await harness.openMenu(tester);
    await tester.ensureVisible(find.byKey(AttendanceOverflowMenuKeys.export));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AttendanceOverflowMenuKeys.export));
    await tester.pumpAndSettle();

    expect(
      harness.router.stack.last,
      AttendanceExportRoute(
        meeting: meetingOfEveryone,
        initialOptions: AttendanceExportOptions(
          period: SingleDayDateTimeRangePreset(day: chosenDay),
          audience: MeetingAudience.onlyServants,
        ),
      ),
    );
  });

  testWidgets('a servant who may only record the attendance is not offered '
      'its export', (tester) async {
    harness.install(
      permissions: RecordAttendanceScreenHarness.recorderPermissions,
      roster: [mina],
    );
    await harness.open(tester, meeting);

    await harness.openMenu(tester);

    expect(find.byKey(AttendanceOverflowMenuKeys.export), findsNothing);
  });
}
