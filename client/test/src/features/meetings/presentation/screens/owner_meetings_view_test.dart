import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/owner_meetings_view.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_summary_tile.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_attendance_button.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_header.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_list.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../router_test_app.dart';
import '../../../../utils.dart';

void main() {
  const meeting = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );
  const secondMeeting = Meeting(
    id: 'meeting-2',
    name: 'اجتماع رابعة ابتدائي',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );
  const archivedMeeting = Meeting(
    id: 'meeting-3',
    name: 'النادي الصيفي',
    audience: MeetingAudience.onlyPersons,
    isArchived: true,
  );
  const servantsMeeting = Meeting(
    id: 'meeting-4',
    name: 'اجتماع الخدام',
    audience: MeetingAudience.onlyServants,
    isArchived: false,
  );
  const service = Service(
    id: 'service-1',
    name: 'خدمة ابتدائي',
    meetings: [meeting],
  );
  const group = Group(id: 'group-1', name: 'كورال', meetings: [meeting]);

  late MockAuthBloc authBloc;
  late KaiselRouterConfig<AppRoute> router;
  late RecordingAnalyticsProvider analytics;

  void signInWith(Set<UserPermission> permissions) =>
      when(() => authBloc.currentUserData).thenReturn(
        User(
          uid: 'uid',
          name: 'خادم',
          permissions: PermissionsSet.fromSet(permissions),
        ),
      );

  setUp(() {
    authBloc = MockAuthBloc();
    analytics = RecordingAnalyticsProvider();
    signInWith(const {
      UserPermission.readAllData,
      UserPermission.recordAllAttendance,
    });
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([analytics], FakeLoggingService()),
      ),
    ]);
  });
  tearDown(defaultTearDown);

  Future<void> pump(WidgetTester tester, Widget view) async {
    router = KaiselRouterConfig<AppRoute>(
      initial: const HomeScreenRoute(),
      builder: (_, route) => Scaffold(
        body: route is HomeScreenRoute
            ? SingleChildScrollView(child: view)
            : null,
      ),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RouterTestApp(router: router),
    );
    await tester.pumpAndSettle();
  }

  for (final (owner, view, statisticsSubject, createIntent) in [
    (
      'service',
      OwnerMeetingsView.ofService(service),
      const ServiceAnalysisSubject(service),
      const CreateMeetingInService(service: service),
    ),
    (
      'group',
      OwnerMeetingsView.ofGroup(group),
      const GroupAnalysisSubject(group),
      const CreateMeetingInGroup(group: group),
    ),
  ]) {
    testWidgets("recording attendance opens the $owner's meeting", (
      tester,
    ) async {
      await pump(tester, view);

      await tester.tap(find.byKey(MeetingsBarHeaderKeys.attendance));
      await tester.pumpAndSettle();

      expect(
        router.router.stack.last,
        const RecordAttendanceRoute(meeting: meeting),
      );
    });

    testWidgets("tapping a meeting of the $owner opens that meeting's page", (
      tester,
    ) async {
      await pump(tester, view);
      await tester.tap(find.byKey(MeetingsBarHeaderKeys.meetings));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(MeetingSummaryTileKeys.selfFor(meeting.id)));
      await tester.pumpAndSettle();

      expect(
        router.router.stack.last,
        ViewMeetingRoute(id: meeting.id, meeting: meeting),
      );
    });

    testWidgets('adding a meeting opens the form of a new one in the $owner', (
      tester,
    ) async {
      await pump(tester, view);
      await tester.tap(find.byKey(MeetingsBarHeaderKeys.meetings));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(MeetingsBarListKeys.addButton));
      await tester.pumpAndSettle();

      expect(
        router.router.stack.last,
        EditMeetingRoute(intent: createIntent),
      );
    });

    testWidgets('a servant without a recording right may not add a meeting to '
        'the $owner', (tester) async {
      signInWith(const {UserPermission.readAllData});
      await pump(tester, view);
      await tester.tap(find.byKey(MeetingsBarHeaderKeys.meetings));
      await tester.pumpAndSettle();

      expect(
        find.byKey(MeetingSummaryTileKeys.selfFor(meeting.id)),
        findsOneWidget,
      );
      expect(find.byKey(MeetingsBarListKeys.addButton), findsNothing);
    });

    testWidgets('the statistics opened are those of the $owner', (
      tester,
    ) async {
      await pump(tester, view);

      await tester.tap(find.byKey(MeetingsBarHeaderKeys.statistics));
      await tester.pumpAndSettle();

      expect(
        router.router.stack.last,
        isA<MeetingsAnalysisRoute>().having(
          (route) => route.subject,
          'subject',
          statisticsSubject,
        ),
      );
    });
  }

  for (final (description, defaultMeeting, target) in [
    ('the default meeting', secondMeeting, secondMeeting),
    ('the first active meeting when there is no default', null, meeting),
    (
      'the first active meeting when the default is archived',
      archivedMeeting,
      meeting,
    ),
  ]) {
    testWidgets('recording attendance goes to $description', (tester) async {
      await pump(
        tester,
        OwnerMeetingsView.ofService(
          Service(
            id: service.id,
            name: service.name,
            defaultMeeting: defaultMeeting,
            meetings: const [archivedMeeting, meeting, secondMeeting],
          ),
        ),
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(MeetingsBarAttendanceButtonKeys.meetingName),
            )
            .data,
        target.name,
      );

      await tester.tap(find.byKey(MeetingsBarHeaderKeys.attendance));
      await tester.pumpAndSettle();

      expect(
        router.router.stack.last,
        RecordAttendanceRoute(meeting: target),
      );
    });
  }

  testWidgets('opening the list of meetings, then its archived part, is '
      'reported, and closing it is not', (tester) async {
    await pump(
      tester,
      OwnerMeetingsView.ofService(
        service.copyWith(meetings: const [meeting, archivedMeeting]),
      ),
    );

    final meetingsHeader = find.byKey(MeetingsBarHeaderKeys.meetings);
    final archivedHeader = find.byKey(MeetingsBarListKeys.archivedHeader);
    for (final header in [
      meetingsHeader,
      archivedHeader,
      archivedHeader,
      meetingsHeader,
    ]) {
      await tester.tap(header);
      await tester.pumpAndSettle();
    }

    expect(
      analytics.trackedEventsOf<EntityMeetingsListOpen>().map(
        (event) => event.isArchived,
      ),
      [false, true],
    );
  });

  testWidgets('without an active meeting there is no attendance to record', (
    tester,
  ) async {
    await pump(
      tester,
      OwnerMeetingsView.ofService(
        const Service(
          id: 'service-1',
          name: 'خدمة ابتدائي',
          defaultMeeting: archivedMeeting,
          meetings: [archivedMeeting],
        ),
      ),
    );

    expect(find.byKey(MeetingsBarHeaderKeys.meetings), findsOneWidget);
    expect(find.byKey(MeetingsBarHeaderKeys.attendance), findsNothing);
  });

  for (final (description, permissions, attendedMeeting, label) in [
    (
      'who may record persons is offered to record attendance',
      {UserPermission.readAllData, UserPermission.recordAllAttendance},
      meeting,
      'تسجيل الحضور',
    ),
    (
      'who may record servants only is offered to view the attendance of '
          'persons',
      {UserPermission.readAllData, UserPermission.recordAllServantsAttendance},
      meeting,
      'عرض الحضور',
    ),
    (
      'who may record servants only is offered to record the attendance of '
          'servants',
      {UserPermission.readAllData, UserPermission.recordAllServantsAttendance},
      servantsMeeting,
      'تسجيل الحضور',
    ),
    (
      'without a recording right is offered to view attendance',
      {UserPermission.readAllData},
      meeting,
      'عرض الحضور',
    ),
  ]) {
    testWidgets('a servant $description', (tester) async {
      signInWith(permissions);

      await pump(
        tester,
        OwnerMeetingsView.ofService(
          Service(
            id: service.id,
            name: service.name,
            meetings: [attendedMeeting],
          ),
        ),
      );

      expect(
        tester
            .widget<Text>(find.byKey(MeetingsBarAttendanceButtonKeys.label))
            .data,
        label,
      );
    });
  }
}
