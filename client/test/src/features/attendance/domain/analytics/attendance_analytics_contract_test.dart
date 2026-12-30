import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/attendance/application/attendance_grouping.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undoable_change.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_mark_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_access.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_section.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_settings.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_time_edit_outcome.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

void main() {
  const serviceMeetingId = 'meeting-1';
  const serviceId = 'service-1';
  const groupMeetingId = 'meeting-2';
  const groupId = 'group-1';
  const standaloneMeetingId = 'meeting-3';
  const person1Id = 'person-1';
  const person2Id = 'person-2';
  const person3Id = 'person-3';
  const person4Id = 'person-4';
  final changedDay = DateTime(2026, 10, 7);
  const changedDayIso = '2026-10-07';
  final today = Clock.fixed(DateTime(2026, 10, 23, 9));
  const serviceMeeting = Meeting(
    id: serviceMeetingId,
    name: 'اجتماع الخدمة',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    serviceId: serviceId,
  );
  const groupMeeting = Meeting(
    id: groupMeetingId,
    name: 'اجتماع المجموعة',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    groupId: groupId,
  );
  const standaloneMeeting = Meeting(
    id: standaloneMeetingId,
    name: 'اجتماع عام',
    audience: MeetingAudience.onlyServants,
    isArchived: false,
  );
  final servantsRosterSettings = withClock(
    today,
    () => AttendanceRosterSettings.of(
      RecordAttendanceLoaded(
        meeting: serviceMeeting,
        selectedDate: DateTime(2026, 10, 23),
        access: const AttendanceRosterAccess(
          rights: AttendanceRecordRights(
            meeting: serviceMeeting,
            canRecordPersons: true,
            canRecordServants: true,
          ),
          audienceView: AttendanceRosterAudienceView.servants,
          isDayOld: false,
        ),
        canChangeKodasVisibility: true,
        presenceFilter: AttendancePresenceFilter.absent,
        grouping: AttendanceGrouping.studyYear,
        sort: AttendanceSorting.byAttendanceTime(),
        rosterStatus: RosterStatus.ready,
        entries: const [],
        gutterLetters: const [],
        presentCount: 3,
        eligibleCount: 10,
        streakWindowDays: 28,
        searchQuery: 'min',
      ),
    ),
  );

  group('Attendance analytics contract =>', () {
    for (final (event, expectedName, expectedProperties)
        in <(AnalyticsEvent, String, Json)>[
          (
            AttendancePersonMark(
              serviceMeeting,
              personId: person1Id,
              newState: AttendanceMarkState.present,
              rosterSettings: servantsRosterSettings,
              isSuccess: true,
            ),
            'attendance:person_mark',
            {
              'meeting_id': serviceMeetingId,
              'service_id': serviceId,
              'is_as_servant': true,
              'is_today': true,
              'sort_type': 'attendanceTime',
              'sort_direction': 'descending',
              'presence_filter': 'absent',
              'is_search_active': true,
              'grouping': 'studyYear',
              'person_id': person1Id,
              'new_state': 'present',
              'is_success': true,
            },
          ),
          (
            AttendanceUndo(
              groupMeeting,
              personId: person2Id,
              undoneChange: AttendanceUndoableChange.markedAbsent,
            ),
            'attendance:undo',
            {
              'meeting_id': groupMeetingId,
              'group_id': groupId,
              'person_id': person2Id,
              'undone_change': 'markedAbsent',
            },
          ),
          (
            AttendanceMeetingSwitch(
              standaloneMeeting,
              fromMeetingId: serviceMeetingId,
            ),
            'attendance:meeting_switch',
            {
              'meeting_id': standaloneMeetingId,
              'from_meeting_id': serviceMeetingId,
            },
          ),
          (
            AttendanceMeetingSelectorDismiss(standaloneMeeting),
            'attendance:meeting_selector_dismiss',
            {'meeting_id': standaloneMeetingId},
          ),
          (
            AttendanceDateChange(
              standaloneMeeting,
              day: changedDay,
              hasRecordsOnDay: true,
            ),
            'attendance:date_change',
            {
              'meeting_id': standaloneMeetingId,
              'date': changedDayIso,
              'has_records_on_day': true,
            },
          ),
          (
            withClock(
              today,
              () => AttendanceViewOnlyShow(
                standaloneMeeting,
                reason: AttendanceRecordingMode.withoutRight,
                day: DateTime(2026, 10, 23),
              ),
            ),
            'attendance:view_only_show',
            {
              'meeting_id': standaloneMeetingId,
              'reason': 'withoutRight',
              'days_ago': 0,
            },
          ),
          (
            withClock(
              today,
              () => AttendanceOldDayEditingToggle(
                standaloneMeeting,
                isOn: true,
                day: changedDay,
              ),
            ),
            'attendance:old_day_editing_toggle',
            {
              'meeting_id': standaloneMeetingId,
              'is_on': true,
              'days_ago': 16,
            },
          ),
          (
            AttendanceAudienceViewToggle(
              standaloneMeeting,
              AttendanceRosterAudienceView.persons,
            ),
            'attendance:audience_toggle',
            {'meeting_id': standaloneMeetingId, 'audience_view': 'persons'},
          ),
          (
            AttendancePresenceFilterChange(
              standaloneMeeting,
              presenceFilter: AttendancePresenceFilter.present,
              isReset: false,
              presentCount: 4,
              eligibleCount: 9,
            ),
            'attendance:presence_filter_change',
            {
              'meeting_id': standaloneMeetingId,
              'presence_filter': 'present',
              'is_reset': false,
              'present_count': 4,
              'eligible_count': 9,
            },
          ),
          (
            AttendanceSearchRun(
              standaloneMeeting,
              query: '+20 100 123',
              resultCount: 1,
            ),
            'attendance:search_run',
            {
              'meeting_id': standaloneMeetingId,
              'query_length': 11,
              'is_phone_query': true,
              'result_count': 1,
            },
          ),
          (
            AttendanceSearchRun(
              standaloneMeeting,
              query: 'مينا',
              resultCount: 5,
            ),
            'attendance:search_run',
            {
              'meeting_id': standaloneMeetingId,
              'query_length': 4,
              'is_phone_query': false,
              'result_count': 5,
            },
          ),
          (
            AttendanceSortChange(standaloneMeeting, AttendanceSorting.byName()),
            'attendance:sort_change',
            {
              'meeting_id': standaloneMeetingId,
              'sort_type': 'name',
              'sort_direction': 'ascending',
            },
          ),
          (
            AttendanceSortChange(
              standaloneMeeting,
              AttendanceSorting.byLastAttendanceTime(),
            ),
            'attendance:sort_change',
            {
              'meeting_id': standaloneMeetingId,
              'sort_type': 'lastAttendanceTime',
              'sort_direction': 'ascending',
            },
          ),
          (
            AttendanceSortReverse(
              standaloneMeeting,
              AttendanceSorting.byAttendanceStreak().withReversedDirection(),
            ),
            'attendance:sort_reverse',
            {
              'meeting_id': standaloneMeetingId,
              'sort_type': 'streak',
              'sort_direction': 'descending',
            },
          ),
          (
            AttendanceSortReverse(
              standaloneMeeting,
              AttendanceSorting.byName().then,
            ),
            'attendance:sort_reverse',
            {
              'meeting_id': standaloneMeetingId,
              'sort_type': 'id',
              'sort_direction': 'ascending',
            },
          ),
          (
            AttendanceGroupingToggle(
              standaloneMeeting,
              AttendanceGrouping.none,
            ),
            'attendance:grouping_toggle',
            {'meeting_id': standaloneMeetingId, 'grouping': 'none'},
          ),
          (
            AttendanceSectionToggle(
              standaloneMeeting,
              section: AttendanceRosterSection(
                ofServants: true,
                studyYear: null,
                entries: [
                  MeetingRosterEntry(
                    asServant: true,
                    person: Person(id: person1Id, name: 'مينا'),
                    attendanceRecord: null,
                    personAttendanceAnalysis: null,
                  ),
                ],
              ),
              isCollapsed: true,
            ),
            'attendance:section_toggle',
            {
              'meeting_id': standaloneMeetingId,
              'is_collapsed': true,
              'section_person_count': 1,
              'audience_view': 'servants',
              'has_study_year': false,
            },
          ),
          (
            AttendanceSectionToggle(
              standaloneMeeting,
              section: AttendanceRosterSection(
                ofServants: false,
                studyYear: StudyYear(order: 3, name: 'ثالثة ابتدائي'),
                entries: const [],
              ),
              isCollapsed: false,
            ),
            'attendance:section_toggle',
            {
              'meeting_id': standaloneMeetingId,
              'is_collapsed': false,
              'section_person_count': 0,
              'audience_view': 'persons',
              'has_study_year': true,
            },
          ),
          (
            AttendanceStreakWindowChange(standaloneMeeting, 56),
            'attendance:streak_window_change',
            {'meeting_id': standaloneMeetingId, 'streak_window_days': 56},
          ),
          (
            AttendanceTimeEdit(
              standaloneMeeting,
              personId: person3Id,
              outcome: AttendanceTimeEditOutcome.saved,
            ),
            'attendance:time_edit',
            {
              'meeting_id': standaloneMeetingId,
              'person_id': person3Id,
              'is_rejected_future': false,
              'is_success': true,
            },
          ),
          (
            AttendancePersonProfileOpen(
              standaloneMeeting,
              personId: person4Id,
            ),
            'attendance:person_profile_open',
            {'meeting_id': standaloneMeetingId, 'person_id': person4Id},
          ),
          (
            AttendanceAnalysisOpen(
              standaloneMeeting,
              CustomDateTimeRangePreset(
                range: DateTimeRange(
                  start: DateTime(2026, 10, 5),
                  end: DateTime(2026, 10, 5),
                ),
              ),
            ),
            'attendance:analysis_open',
            {'meeting_id': standaloneMeetingId, 'range_preset': 'custom'},
          ),
          (
            AttendanceRetry(standaloneMeeting),
            'attendance:retry',
            {'meeting_id': standaloneMeetingId},
          ),
        ]) {
      test('$expectedName sends $expectedProperties', () {
        expect(
          event,
          isA<AnalyticsEvent>()
              .having((event) => event.name, 'name', expectedName)
              .having(
                (event) => event.properties,
                'properties',
                expectedProperties,
              ),
        );
      });
    }
  });
}
