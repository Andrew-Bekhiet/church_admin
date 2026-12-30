import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/attendee_demographic_day.dart';
import 'package:church_admin/src/core/services/share_service.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_cubit.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_auth_bloc.dart';
import '../../../fakes/mock_database_service.dart';
import '../../../fakes/mock_functions_service.dart';
import '../../../fakes/mock_meetings_dao.dart';
import '../../../fakes/recording_analytics_provider.dart';

class MockExportOperationsStorage extends Mock
    implements ExportOperationsStorage {}

class RecordingShareService extends Fake implements ShareService {
  final sharedPaths = <String>[];

  @override
  Future<void> shareFile(String path) async => sharedPaths.add(path);
}

class MockConnectivityService extends Mock implements ConnectivityService {}

class _FakeAttendanceAnalysis extends Fake
    implements MeetingsAttendanceAnalysis {
  @override
  final Set<DateTime> heldDays;

  _FakeAttendanceAnalysis(this.heldDays);
}

class AttendanceExportFixture {
  static const service = Service(id: 'service', name: 'خدمة ابتدائي');
  static final fourthYear = StudyYear(order: 4, name: 'رابعة ابتدائي');
  static final fifthYear = StudyYear(order: 5, name: 'خامسة ابتدائي');

  static User userWith({
    Set<UserPermission> permissions = const {},
    List<AdminOnData> adminOn = const [],
  }) => User(
    uid: 'uid',
    name: 'User',
    person: Person(id: 'person-uid', name: 'User'),
    permissions: PermissionsSet.fromSet(permissions),
    adminOn: adminOn,
    photoUpdatedAt: DateTime(2026),
    lastEdit: LastRecordedByInfo(time: DateTime(2026), recordedBy: 'system'),
  );

  static MeetingRosterEntry createPersonRosterEntry(
    String id, {
    StudyYear? studyYear,
    Gender gender = Gender.male,
  }) => MeetingRosterEntry(
    asServant: false,
    person: Person(id: id, name: id, studyYear: studyYear, gender: gender),
    attendanceRecord: null,
    personAttendanceAnalysis: null,
  );

  static MeetingRosterEntry createServantRosterEntry(String id) =>
      MeetingRosterEntry(
        asServant: true,
        person: Person(id: id, name: id),
        attendanceRecord: null,
        personAttendanceAnalysis: null,
      );

  static DateTime october(int day) => DateTime(2026, 10, day);

  static DateTimeRangePreset daysOfOctober(int from, int to) =>
      CustomDateTimeRangePreset(
        range: DateTimeRange(
          start: october(from),
          end: october(to),
        ),
      );

  final database = MockDatabaseService();
  final meetingsDao = MockMeetingsDAO();
  final functionsService = MockFunctionsService();
  final exportOperationsStorage = MockExportOperationsStorage();
  final connectivityService = MockConnectivityService();
  final authBloc = MockAuthBloc();
  final shareService = RecordingShareService();
  final analytics = RecordingAnalyticsProvider();
  final logging = FakeLoggingService();

  late final overrides = [
    databaseServiceProvider.overrideWithValue(database),
    functionsServiceProvider.overrideWithValue(functionsService),
    ExportOperationsStorage.provider.overrideWithValue(exportOperationsStorage),
    connectivityServiceProvider.overrideWithValue(connectivityService),
    authBlocProvider.overrideWithValue(authBloc),
    shareServiceProvider.overrideWithValue(shareService),
    analyticsServiceProvider.overrideWithValue(
      AnalyticsService([analytics], logging),
    ),
    loggingServiceProvider.overrideWithValue(logging),
  ];

  Set<DateTime> heldDays = {};
  List<AttendeeDemographicDay> attendeeDemographicDays = [];
  List<MeetingRosterEntry> roster = [];
  bool isConnected = true;
  int savedFilesDeletionsCount = 0;

  User? currentUser;

  AttendanceExportFixture({required User user}) : currentUser = user {
    registerFallbackValue(
      const Meeting(
        id: 'fallback',
        name: 'fallback',
        audience: MeetingAudience.personsAndServants,
        isArchived: false,
      ),
    );

    when(() => database.meetings).thenReturn(meetingsDao);
    when(() => authBloc.currentUserData).thenAnswer((_) => currentUser);
    when(
      () => meetingsDao.getMeetingRoster(
        meetingId: any(named: 'meetingId'),
        groupByStudyYear: any(named: 'groupByStudyYear'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (invocation) async =>
          roster.take(invocation.namedArguments[#limit] as int).toList(),
    );
    when(
      () => meetingsDao.getFullAttendanceAnalysis(any()),
    ).thenAnswer((_) async => _FakeAttendanceAnalysis(heldDays));
    when(
      () => meetingsDao.getAttendeeDemographicDays(any()),
    ).thenAnswer((_) async => attendeeDemographicDays);
    when(
      () => exportOperationsStorage.deletionsCount,
    ).thenAnswer((_) => savedFilesDeletionsCount);
    when(
      connectivityService.isConnected,
    ).thenAnswer((_) async => isConnected);
  }

  AttendanceExportCubit createCubit({
    required Meeting meeting,
    required AttendanceExportOptions options,
  }) => AttendanceExportCubit(
    meeting: meeting,
    initialOptions: options,
    meetingsDao: meetingsDao,
    functionsService: functionsService,
    exportOperationsStorage: exportOperationsStorage,
    connectivityService: connectivityService,
    shareService: shareService,
    readCurrentUser: () => currentUser,
    analyticsService: AnalyticsService([analytics], logging),
    loggingService: logging,
  );
}
