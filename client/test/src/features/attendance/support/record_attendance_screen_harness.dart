import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/app_typography.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_sync_status_dao.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/domain/models/kodas_record.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/record_attendance_screen.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_app_bar.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_date_chip.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_overflow_menu.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_view_only_chip.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_auth_bloc.dart';
import '../../../fakes/mock_database_service.dart';
import '../../../fakes/mock_history_dao.dart';
import '../../../fakes/mock_image_url_cache_service.dart';
import '../../../fakes/mock_meetings_dao.dart';
import '../../../fakes/mock_viewable_object_service.dart';
import '../../../test_provider_scope.dart';
import '../../../utils.dart';

class _MockFingerprintSyncStatusDAO extends Mock
    implements FingerprintSyncStatusDAO {}

final class RecordAttendanceScreenHarness {
  static const Set<UserPermission> viewerPermissions = {
    UserPermission.readAllData,
  };
  static const Set<UserPermission> recorderPermissions = {
    UserPermission.readAllData,
    UserPermission.recordAllAttendance,
  };

  static const String _recordedCommunionId = 'kodas-1';

  static final DateTime today = DateTime(2026, 12, 26);
  static final DateTime oldDay = DateTime(2026, 12, 5);
  static final DateTime _now = DateTime.utc(2026, 12, 26, 10);

  static Finder get communionSetting =>
      find.byKey(AttendanceOverflowMenuKeys.communionSetting);
  static Finder get oldDayEditing =>
      find.byKey(AttendanceOverflowMenuKeys.oldDayEditing);
  static Finder get viewOnlyChip => find.byKey(AttendanceViewOnlyChipKeys.self);

  static void testScreen(String description, WidgetTesterCallback body) =>
      testWidgets(
        description,
        (tester) => withClock(Clock.fixed(_now), () => body(tester)),
      );

  static Finder cardOf(Person person) =>
      find.byKey(AttendancePersonCardKeys.entry(person.id, asServant: false));

  static Finder communionOf(Person person) =>
      find.byKey(AttendancePersonCardKeys.communionFor(person.id));

  static Future<void> prepareSuite() async {
    const meeting = Meeting(
      id: 'fallback',
      name: 'اجتماع',
      audience: MeetingAudience.onlyPersons,
      isArchived: false,
    );
    await initializeDateFormatting('ar');
    registerFallbackValue(meeting);
    registerFallbackValue(const MeetingAnalysisSubject(meeting));
    registerFallbackValue(
      DateTimeRange(start: DateTime(2026), end: DateTime(2026)),
    );
    registerFallbackValue(Person(id: 'fallback', name: 'مخدوم'));
    for (final MapEntry(key: family, value: asset) in const {
      AppTypography.cairo: 'assets/fonts/Cairo-VariableFont.ttf',
      AppTypography.elMessiri: 'assets/fonts/ElMessiri-VariableFont.ttf',
    }.entries) {
      final fontLoader = FontLoader(family)..addFont(rootBundle.load(asset));
      await fontLoader.load();
    }
  }

  final MockMeetingsDAO meetings = MockMeetingsDAO();
  final MockHistoryDAO history = MockHistoryDAO();
  final BehaviorSubject<User?> _signedInUser = BehaviorSubject();
  late final KaiselRouter<AppRoute> router;

  void install({
    required Set<UserPermission> permissions,
    required List<Person> roster,
    List<PersonMeetingAttendanceAnalysis> analyses = const [],
    List<AttendanceRecord> attendance = const [],
    List<Person> communicants = const [],
  }) {
    _stubMeetings(roster: roster, analyses: analyses, attendance: attendance);
    _stubHistory(communicants);

    final database = MockDatabaseService();
    when(() => database.meetings).thenReturn(meetings);
    when(() => database.history).thenReturn(history);
    final fingerprintSyncStatus = _MockFingerprintSyncStatusDAO();
    when(
      fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
    ).thenAnswer((_) => Stream.value(null));
    when(
      () => database.fingerprintSyncStatus,
    ).thenReturn(fingerprintSyncStatus);

    _signedInUser.add(_userWith(permissions));
    addTearDown(_signedInUser.close);
    final authBloc = MockAuthBloc();
    when(
      () => authBloc.currentUserData,
    ).thenAnswer((_) => _signedInUser.value);
    when(() => authBloc.userDataStream).thenAnswer((_) => _signedInUser);

    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);

    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      databaseServiceProvider.overrideWithValue(database),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
    ]);
    addTearDown(defaultTearDown);
  }

  Future<void> changePermissions(
    WidgetTester tester,
    Set<UserPermission> permissions,
  ) async {
    _signedInUser.add(_userWith(permissions));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, Meeting meeting) async {
    final routerConfig = KaiselRouterConfig<AppRoute>(
      initial: RecordAttendanceRoute(meeting: meeting),
      builder: (context, route) => switch (route) {
        RecordAttendanceRoute(:final meeting) => RecordAttendanceScreen(
          meeting: meeting,
        ),
        _ => const Scaffold(),
      },
    );
    router = routerConfig.router;
    addTearDown(routerConfig.dispose);

    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp.router(
            routerConfig: routerConfig,
            scaffoldMessengerKey: scaffoldMessengerKey,
            locale: const Locale('ar', 'EG'),
            supportedLocales: const [Locale('ar', 'EG')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: ThemingService.getDefault(
              isDark: false,
              greatFeastTheme: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(RecordAttendanceCubit.searchDebounce);
  }

  Future<void> pickDay(WidgetTester tester, DateTime day) async {
    tester
        .widget<AttendanceDateChip>(find.byKey(AttendanceAppBarKeys.dateChip))
        .onDateSelected(day);
    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byKey(AttendanceAppBarKeys.overflowMenu));
    await tester.pumpAndSettle();
  }

  Future<void> toggleOldDayEditingFromMenu(WidgetTester tester) async {
    await openMenu(tester);
    await tester.tap(oldDayEditing);
    await tester.pumpAndSettle();
  }

  void verifyMarkedPresent(Person person, {required DateTime on}) => verify(
    () => meetings.markAttendance(
      meetingId: any(named: 'meetingId'),
      personId: person.id,
      datetime: any(named: 'datetime', that: _isOnDay(on)),
    ),
  );

  void verifyNobodyMarkedPresent() => verifyNever(
    () => meetings.markAttendance(
      meetingId: any(named: 'meetingId'),
      personId: any(named: 'personId'),
      datetime: any(named: 'datetime'),
      asServant: any(named: 'asServant'),
    ),
  );

  void verifyCommunionRecorded(Person person, {required DateTime on}) => verify(
    () => history.recordKodas(
      personId: person.id,
      day: any(named: 'day', that: _isOnDay(on)),
    ),
  );

  void verifyRecordedCommunionTakenBack() => verify(
    () => history.deleteKodas(kodasRecordId: _recordedCommunionId),
  );

  void verifyNoCommunionRecorded() => verifyNever(
    () => history.recordKodas(
      personId: any(named: 'personId'),
      day: any(named: 'day'),
    ),
  );

  Matcher _isOnDay(DateTime day) => predicate<DateTime>(
    (recorded) => DateUtils.isSameDay(recorded, day),
    'is on $day',
  );

  User _userWith(Set<UserPermission> permissions) => User(
    uid: 'uid',
    name: 'خادم',
    permissions: PermissionsSet.fromSet(permissions),
  );

  void _stubMeetings({
    required List<Person> roster,
    required List<PersonMeetingAttendanceAnalysis> analyses,
    required List<AttendanceRecord> attendance,
  }) {
    when(
      () => meetings.getMeetingRoster(
        meetingId: any(named: 'meetingId'),
        groupByStudyYear: any(named: 'groupByStudyYear'),
      ),
    ).thenAnswer(
      (_) async => [
        for (final person in roster)
          MeetingRosterEntry(
            asServant: false,
            person: person,
            attendanceRecord: null,
            personAttendanceAnalysis: null,
          ),
      ],
    );
    when(
      () => meetings.streamAttendanceHistory(
        meetingId: any(named: 'meetingId'),
        fromDate: any(named: 'fromDate'),
        toDate: any(named: 'toDate'),
      ),
    ).thenAnswer((_) => Stream.value(attendance));
    when(
      () => meetings.getAttendanceAnalyses(
        meeting: any(named: 'meeting'),
        range: any(named: 'range'),
        asServant: any(named: 'asServant'),
      ),
    ).thenAnswer((_) async => analyses);
    when(
      () => meetings.getMeetingsAttendanceAnalysis(
        subject: any(named: 'subject'),
        range: any(named: 'range'),
      ),
    ).thenAnswer(
      (_) async => MeetingsAttendanceAnalysis(title: '', meetings: const []),
    );
    when(
      () => meetings.markAttendance(
        meetingId: any(named: 'meetingId'),
        personId: any(named: 'personId'),
        datetime: any(named: 'datetime'),
        asServant: any(named: 'asServant'),
      ),
    ).thenAnswer(
      (invocation) async => AttendanceRecord(
        id: 'attendance-1',
        meetingId: invocation.namedArguments[#meetingId] as String,
        personId: invocation.namedArguments[#personId] as String,
        datetime: invocation.namedArguments[#datetime] as DateTime,
        asServant: false,
      ),
    );
  }

  void _stubHistory(List<Person> communicants) {
    when(
      () => history.streamDayKodas(day: any(named: 'day')),
    ).thenAnswer(
      (invocation) => Stream.value([
        for (final person in communicants)
          KodasRecord(
            id: 'communion-${person.id}',
            personId: person.id,
            day: invocation.namedArguments[#day] as DateTime,
          ),
      ]),
    );
    when(
      () => history.recordKodas(
        personId: any(named: 'personId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer(
      (invocation) async => KodasRecord(
        id: _recordedCommunionId,
        personId: invocation.namedArguments[#personId] as String,
        day: invocation.namedArguments[#day] as DateTime,
      ),
    );
    when(
      () => history.deleteKodas(kodasRecordId: any(named: 'kodasRecordId')),
    ).thenAnswer(
      (invocation) async => KodasRecord(
        id: invocation.namedArguments[#kodasRecordId] as String,
        personId: '',
        day: oldDay,
      ),
    );
  }
}
