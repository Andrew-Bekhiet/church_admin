import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_fact.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_fact_row.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_recording_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';

void main() {
  const sundaySchool = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );
  final onFridayMorning = sundaySchool.copyWith(
    autoAttendanceWeekday: DateTime.friday,
    autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
    autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 30),
  );

  Future<void> pumpCardOf(WidgetTester tester, Meeting meeting) =>
      tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: MeetingRecordingCard(meeting: meeting),
        ),
      );

  String? shownValueIn(WidgetTester tester, Key fact, {required Key value}) =>
      tester.textIn(
        find.descendant(of: find.byKey(fact), matching: find.byKey(value)),
      );

  String? factOf(WidgetTester tester, Key key) =>
      shownValueIn(tester, key, value: MeetingFactKeys.value);

  String? rowOf(WidgetTester tester, Key key) =>
      shownValueIn(tester, key, value: MeetingFactRowKeys.value);

  testWidgets('the card says whether communion and servants are recorded', (
    tester,
  ) async {
    (String?, String?) communionAndServants() => (
      rowOf(tester, MeetingRecordingCardKeys.showsCommunionCheckbox),
      rowOf(tester, MeetingRecordingCardKeys.recordsServants),
    );
    await pumpCardOf(
      tester,
      onFridayMorning.copyWith(
        showKodasCheckbox: true,
        autoAttendanceRecordsServants: false,
      ),
    );
    expect(communionAndServants(), ('نعم', 'لا'));

    await pumpCardOf(
      tester,
      onFridayMorning.copyWith(
        showKodasCheckbox: false,
        autoAttendanceRecordsServants: true,
      ),
    );

    expect(communionAndServants(), ('لا', 'نعم'));
  });

  testWidgets('a meeting without a schedule shows no punch windows', (
    tester,
  ) async {
    await pumpCardOf(tester, sundaySchool);

    expect(
      rowOf(tester, MeetingRecordingCardKeys.autoAttendance),
      'غير مفعّل',
    );
    expect(find.byKey(MeetingRecordingCardKeys.attendanceWindow), findsNothing);
    expect(find.byKey(MeetingRecordingCardKeys.communionWindow), findsNothing);
  });

  testWidgets('a scheduled meeting shows its weekday and punch windows', (
    tester,
  ) async {
    final scheduled = onFridayMorning.copyWith(
      autoCommunionStartTime: const TimeOfDay(hour: 7, minute: 0),
      autoCommunionEndTime: const TimeOfDay(hour: 8, minute: 45),
    );
    await pumpCardOf(tester, scheduled);

    expect(
      rowOf(tester, MeetingRecordingCardKeys.autoAttendance),
      contains('الجمعة'),
    );
    expect(
      (
        factOf(tester, MeetingRecordingCardKeys.attendanceWindow),
        factOf(tester, MeetingRecordingCardKeys.communionWindow),
      ),
      ('من ٩:٠٠ ص إلى ١١:٣٠ ص', 'من ٧:٠٠ ص إلى ٨:٤٥ ص'),
    );
  });

  testWidgets(
    'whether fingerprints record servants is shown only where they attend',
    (tester) async {
      final recordsServants = find.byKey(
        MeetingRecordingCardKeys.recordsServants,
      );
      await pumpCardOf(
        tester,
        onFridayMorning,
      );
      expect(recordsServants, findsOneWidget);

      await pumpCardOf(
        tester,
        onFridayMorning.copyWith(audience: MeetingAudience.onlyPersons),
      );

      expect(recordsServants, findsNothing);
    },
  );
}
