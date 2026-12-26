import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_auth_bloc.dart';
import '../../../fakes/mock_database_service.dart';
import '../../../fakes/mock_history_dao.dart';
import '../../../fakes/mock_image_url_cache_service.dart';
import '../../../fakes/mock_meetings_dao.dart';
import '../../../fakes/mock_viewable_object_service.dart';
import '../../../utils.dart';

class _MockFingerprintSyncStatusDAO extends Mock
    implements FingerprintSyncStatusDAO {}

final class RecordAttendanceScreenHarness {
  final MockMeetingsDAO meetings = MockMeetingsDAO();
  final MockHistoryDAO history = MockHistoryDAO();
  late final KaiselRouter<AppRoute> router;

  void install({
    required Set<UserPermission> permissions,
    required List<Person> roster,
    List<PersonMeetingAttendanceAnalysis> analyses = const [],
  }) {
    _stubMeetings(roster: roster, analyses: analyses);
    _stubHistory();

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

    final user = User(
      uid: 'uid',
      name: 'خادم',
      permissions: PermissionsSet.fromSet(permissions),
    );
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(user);
    when(
      () => authBloc.userDataStream,
    ).thenAnswer((_) => Stream.value(user));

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
      MaterialApp.router(
        routerConfig: routerConfig,
        scaffoldMessengerKey: scaffoldMessengerKey,
        locale: const Locale('ar', 'EG'),
        supportedLocales: const [Locale('ar', 'EG')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemingService.getDefault(
          isDarkOverride: false,
          greatFeastThemeOverride: false,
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

  void _stubMeetings({
    required List<Person> roster,
    required List<PersonMeetingAttendanceAnalysis> analyses,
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
    ).thenAnswer((_) => Stream.value(const []));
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

  void _stubHistory() {
    when(
      () => history.streamDayKodas(day: any(named: 'day')),
    ).thenAnswer((_) => Stream.value(const []));
    when(
      () => history.recordKodas(
        personId: any(named: 'personId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer(
      (invocation) async => KodasRecord(
        id: 'kodas-1',
        personId: invocation.namedArguments[#personId] as String,
        day: invocation.namedArguments[#day] as DateTime,
      ),
    );
  }
}
