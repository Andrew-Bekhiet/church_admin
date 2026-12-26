import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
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

  static MeetingRosterEntry person(
    String id, {
    StudyYear? studyYear,
    Gender gender = Gender.male,
  }) => MeetingRosterEntry(
    asServant: false,
    person: Person(id: id, name: id, studyYear: studyYear, gender: gender),
    attendanceRecord: null,
    personAttendanceAnalysis: null,
  );

  static MeetingRosterEntry servant(String id) => MeetingRosterEntry(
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

  static MeetingDayDemographicCounts personsOn(
    DateTime day, {
    StudyYear? studyYear,
    Gender gender = Gender.any,
  }) => MeetingDayDemographicCounts(
    day: day,
    studyYearId: studyYear?.order,
    studyYearName: studyYear?.name,
    gender: gender,
    personsCount: 1,
    servantsCount: 0,
    totalCount: 1,
  );

  static MeetingsAttendanceAnalysis attendanceOf(
    Meeting meeting,
    List<MeetingDayDemographicCounts> demographics,
  ) => MeetingsAttendanceAnalysis(
    title: meeting.name,
    meetings: [
      MeetingAttendanceSummary(meeting: meeting, demographics: demographics),
    ],
  );

  final database = MockDatabaseService();
  final meetingsDao = MockMeetingsDAO();
  final functionsService = MockFunctionsService();
  final exportOperationsStorage = MockExportOperationsStorage();
  final connectivityService = MockConnectivityService();
  final authBloc = MockAuthBloc();
  final shareService = RecordingShareService();
  final analytics = RecordingAnalyticsProvider();

  late final overrides = [
    databaseServiceProvider.overrideWithValue(database),
    functionsServiceProvider.overrideWithValue(functionsService),
    ExportOperationsStorage.provider.overrideWithValue(exportOperationsStorage),
    connectivityServiceProvider.overrideWithValue(connectivityService),
    authBlocProvider.overrideWithValue(authBloc),
    shareServiceProvider.overrideWithValue(shareService),
    analyticsServiceProvider.overrideWithValue(
      AnalyticsService([analytics], FakeLoggingService()),
    ),
    loggingServiceProvider.overrideWithValue(FakeLoggingService()),
  ];

  Set<DateTime> heldDays = {};
  List<MeetingRosterEntry> roster = [];
  bool isConnected = true;

  AttendanceExportFixture({required User user}) {
    registerFallbackValue(
      const Meeting(
        id: 'fallback',
        name: 'fallback',
        audience: MeetingAudience.personsAndServants,
        isArchived: false,
      ),
    );

    when(() => database.meetings).thenReturn(meetingsDao);
    when(() => authBloc.currentUserData).thenReturn(user);
    when(
      () => meetingsDao.getMeetingRoster(
        meetingId: any(named: 'meetingId'),
        groupByStudyYear: any(named: 'groupByStudyYear'),
      ),
    ).thenAnswer((_) async => roster);
    when(() => meetingsDao.getFullAttendanceAnalysis(any())).thenAnswer(
      (invocation) async => attendanceOf(
        invocation.positionalArguments.single as Meeting,
        [for (final day in heldDays) personsOn(day)],
      ),
    );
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
    authBloc: authBloc,
    shareService: shareService,
    analyticsService: AnalyticsService([analytics], FakeLoggingService()),
  );
}
