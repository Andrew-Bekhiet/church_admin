import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/attendance_export_fixture.dart';

void main() {
  group('attendance export analytics contract', () {
    const meeting = Meeting(
      id: 'meeting',
      name: 'اجتماع',
      audience: MeetingAudience.personsAndServants,
      isArchived: false,
    );
    const duration = Duration(seconds: 5);

    final contracts = <(AnalyticsEvent, String, Json)>[
      (
        AttendanceExportStart(
          meeting,
          AttendanceExportOptions(
            period: AttendanceExportFixture.daysOfOctober(1, 3),
            audience: MeetingAudience.onlyPersons,
            studyYears: const {4},
          ),
        ),
        'attendance_export:export_start',
        {
          'meeting_id': meeting.id,
          'audience': 'onlyPersons',
          'range_days': 3,
          'has_study_year_filter': true,
          'has_gender_filter': false,
        },
      ),
      (
        const AttendanceExportFinish(duration: duration),
        'attendance_export:export_finish',
        {'is_success': true, 'duration_seconds': duration.inSeconds},
      ),
      (
        const AttendanceExportFinish(
          duration: duration,
          failure: AttendanceExportFailure.offline,
        ),
        'attendance_export:export_finish',
        {
          'is_success': false,
          'failure': 'offline',
          'duration_seconds': duration.inSeconds,
        },
      ),
      (
        const AttendanceExportFileOpen(),
        'attendance_export:file_open',
        {},
      ),
      (
        const AttendanceExportFileShare(),
        'attendance_export:file_share',
        {},
      ),
    ];

    for (final (event, expectedName, expectedProperties) in contracts) {
      final sentKeys = expectedProperties.isEmpty
          ? 'no properties'
          : expectedProperties.keys.join(', ');

      test('$expectedName sends $sentKeys', () {
        expect(event.name, expectedName);
        expect(event.properties, expectedProperties);
      });
    }
  });
}
