import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_functions_service.dart';
import '../../../fakes/mock_meetings_dao.dart';
import '../../../fakes/recording_analytics_provider.dart';

class MockExportOperationsStorage extends Mock
    implements ExportOperationsStorage {}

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

  final meetingsDao = MockMeetingsDAO();
  final functionsService = MockFunctionsService();
  final exportOperationsStorage = MockExportOperationsStorage();
  final connectivityService = MockConnectivityService();
  final analytics = RecordingAnalyticsProvider();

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
    readCurrentUser: () => currentUser,
    analyticsService: AnalyticsService([analytics], FakeLoggingService()),
  );
}
