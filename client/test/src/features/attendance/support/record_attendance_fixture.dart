import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undoable_change.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/data_analysis/data/models/meeting_day_demographic_counts.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart' show pumpEventQueue;
import 'package:material_ui/material_ui.dart' show VoidCallback;
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';

final class RecordAttendanceFixture {
  static const String meetingId = 'meeting-1';
  static const String otherMeetingId = 'meeting-2';
  static const String serviceId = 'service-1';

  static final DateTime today = DateTime(2026, 7, 2);
  static final Clock clockOnToday = Clock.fixed(DateTime.utc(2026, 7, 2, 10));

  static Future<RecordAttendanceLoaded> readyRoster(
    RecordAttendanceCubit cubit,
  ) => cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
    (s) => s.rosterStatus == RosterStatus.ready,
  );

  static Future<RecordAttendanceLoaded> attendedRoster(
    RecordAttendanceCubit cubit,
  ) => cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
    (s) => s.entries.firstOrNull?.attended ?? false,
  );

  final dao = MockMeetingsDAO();
  final authBloc = MockAuthBloc();
  final presenter = FakeAttendanceUndoPresenter();
  final analytics = RecordingAnalyticsProvider();
  final fakeTime = FakeAsync();

  final attendanceController =
      StreamController<List<AttendanceRecord>>.broadcast();
  final presentCountController = StreamController<int?>.broadcast();
  final eligibleCountController = StreamController<int?>.broadcast();
  final _userChanges = StreamController<User?>.broadcast();

  Meeting meeting = RecordAttendanceFixture.makeMeeting();
  User? user = RecordAttendanceFixture.userWithPersonsOnlyRecordRights();

  List<MeetingRosterEntry> rosterPersons = [];
  List<AttendanceRecord> attendanceRecords = [];
  Set<DateTime> recordedDays = const {};
  AttendanceRecord? markAttendanceRecord;
  AttendanceRecord? unmarkAttendanceRecord;

  RecordAttendanceFixture() {
    when(() => authBloc.currentUserData).thenAnswer((_) => user);
    when(
      () => authBloc.userDataStream,
    ).thenAnswer((_) => _userChanges.stream.startWith(user));

    when(
      () => dao.getMeetingsAttendanceAnalysis(
        subject: any(named: 'subject'),
        range: any(named: 'range'),
      ),
    ).thenAnswer(
      (_) async => MeetingsAttendanceAnalysis(
        title: meeting.name,
        meetings: recordedDays.isEmpty
            ? const []
            : [
                MeetingAttendanceSummary(
                  meeting: meeting,
                  demographics: recordedDays
                      .map(
                        (d) => MeetingDayDemographicCounts(
                          day: d,
                          personsCount: 1,
                          servantsCount: 0,
                          totalCount: 1,
                        ),
                      )
                      .toList(),
                ),
              ],
      ),
    );

    when(
      () => dao.getMeetingRoster(
        meetingId: any(named: 'meetingId'),
        groupByStudyYear: any(named: 'groupByStudyYear'),
      ),
    ).thenAnswer((_) async => rosterPersons);

    when(
      () => dao.streamAttendanceHistory(
        meetingId: any(named: 'meetingId'),
        fromDate: any(named: 'fromDate'),
        toDate: any(named: 'toDate'),
      ),
    ).thenAnswer(
      (_) => attendanceRecords.isEmpty
          ? attendanceController.stream
          : attendanceController.stream.startWith(attendanceRecords),
    );

    when(
      () => dao.markAttendance(
        meetingId: any(named: 'meetingId'),
        personId: any(named: 'personId'),
        datetime: any(named: 'datetime'),
        asServant: any(named: 'asServant'),
      ),
    ).thenAnswer((_) async => markAttendanceRecord!);

    when(
      () => dao.unmarkAttendance(
        attendanceRecordId: any(named: 'attendanceRecordId'),
      ),
    ).thenAnswer((_) async => unmarkAttendanceRecord!);

    when(
      () => dao.getAttendanceAnalyses(
        meeting: any(named: 'meeting'),
        range: any(named: 'range'),
        asServant: any(named: 'asServant'),
      ),
    ).thenAnswer((_) async => const []);
  }

  RecordAttendanceCubit createCubit({DateTime? initialDate, Clock? clock}) =>
      withClock(
        clock ?? clockOnToday,
        () => RecordAttendanceCubit(
          meeting: meeting,
          initialDate: initialDate ?? today,
          dao: dao,
          authBloc: authBloc,
          presenter: presenter,
          analyticsService: AnalyticsService([analytics], FakeLoggingService()),
          loggingService: FakeLoggingService(),
        ),
      );

  Future<void> pickDay(
    RecordAttendanceCubit cubit,
    DateTime day, {
    required List<AttendanceRecord> records,
  }) async {
    withClock(clockOnToday, () => cubit.selectDate(day));
    attendanceController.add(records);
    await pumpEventQueue();
  }

  Future<void> refreshUser(User? refreshed) async {
    user = refreshed;
    _userChanges.add(refreshed);
    await pumpEventQueue();
  }

  void typeSearchUntilSettled(
    RecordAttendanceCubit cubit,
    List<String> keystrokes,
  ) => fakeTime.run((time) {
    keystrokes.forEach(cubit.onSearch);
    time.elapse(RecordAttendanceCubit.searchDebounce);
  });

  Json get meetingProperties => {
    'meeting_id': meeting.id,
    'service_id': meeting.serviceId,
  };

  static Meeting makeMeeting({
    String id = meetingId,
    MeetingAudience audience = MeetingAudience.onlyPersons,
    String serviceId = RecordAttendanceFixture.serviceId,
  }) => Meeting(
    id: id,
    name: 'Test Meeting',
    audience: audience,
    isArchived: false,
    serviceId: serviceId,
  );

  static MeetingRosterEntry rosterPerson(String personId) => MeetingRosterEntry(
    asServant: false,
    person: Person(id: personId, name: 'Person $personId'),
    attendanceRecord: null,
    personAttendanceAnalysis: null,
  );

  static MeetingRosterEntry rosterPersonWithPhones(
    String personId,
    List<String> phones,
  ) => MeetingRosterEntry(
    asServant: false,
    person: Person(id: personId, name: 'Person $personId'),
    attendanceRecord: null,
    personAttendanceAnalysis: null,
    phones: phones,
  );

  static AttendanceRecord makeRecord(
    String personId, {
    String id = 'att-1',
    bool asServant = false,
  }) => AttendanceRecord(
    id: id,
    meetingId: meetingId,
    personId: personId,
    datetime: DateTime(2026, 7, 2, 10),
    asServant: asServant,
  );

  static User userWithoutRecordRights() => userWithPermissions({
    UserPermission.readAllData,
  });

  static User userRecordingPersonsOf(String serviceId) => User(
    uid: 'uid',
    name: 'User',
    adminOn: [
      AdminOnData(
        permissionId: 'scope-$serviceId',
        service: Service(id: serviceId, name: 'Service'),
        serviceAllowRecordAttendance: true,
      ),
    ],
  );

  static User userWithPermissions(Set<UserPermission> permissions) => User(
    uid: 'uid',
    name: 'User',
    permissions: PermissionsSet.fromSet(permissions),
  );

  static User userWithPersonsOnlyRecordRights() => User(
    uid: 'uid',
    name: 'User',
    person: Person(id: 'person-uid', name: 'User'),
    permissions: const PermissionsSet.fromSet({
      UserPermission.readAllData,
      UserPermission.recordAllAttendance,
    }),
    photoUpdatedAt: DateTime(2026),
    lastEdit: LastRecordedByInfo(time: DateTime(2026), recordedBy: 'system'),
  );

  static User userWithBothRecordRights() => User(
    uid: 'uid',
    name: 'User',
    person: Person(id: 'person-uid', name: 'User'),
    permissions: const PermissionsSet.fromSet({
      UserPermission.readAllData,
      UserPermission.recordAllAttendance,
      UserPermission.recordAllServantsAttendance,
    }),
    photoUpdatedAt: DateTime(2026),
    lastEdit: LastRecordedByInfo(time: DateTime(2026), recordedBy: 'system'),
  );

  Future<void> dispose() => Future.wait([
    attendanceController.close(),
    presentCountController.close(),
    eligibleCountController.close(),
  ]);
}

final class MockMeetingsDAO extends Mock implements MeetingsDAO {}

final class MockAuthBloc extends Mock implements AuthBloc {}

final class FakeAttendanceUndoPresenter implements AttendanceUndoPresenter {
  final List<String> shownErrors = [];
  final List<VoidCallback> _undos = [];

  bool get hasOfferedUndo => _undos.isNotEmpty;

  @override
  void showUndo({
    required String personName,
    required AttendanceUndoableChange change,
    required VoidCallback onUndo,
  }) => _undos.add(onUndo);

  void undoLast() => _undos.last();

  @override
  void showError(String message) => shownErrors.add(message);
}
