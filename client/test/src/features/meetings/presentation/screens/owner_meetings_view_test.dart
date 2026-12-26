import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';

void main() {
  const meeting = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.onlyPersons,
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
    signInWith(const {
      UserPermission.readAllData,
      UserPermission.recordAllAttendance,
    });
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
      viewableObjectServiceProvider.overrideWith(
        (_) => ViewableObjectService(router: router.router),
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
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  for (final (owner, view, statisticsSubject) in [
    (
      'service',
      OwnerMeetingsView.ofService(service),
      const ServiceAnalysisSubject(service),
    ),
    (
      'group',
      OwnerMeetingsView.ofGroup(group),
      const GroupAnalysisSubject(group),
    ),
  ]) {
    testWidgets("recording attendance opens the $owner's meeting", (
      tester,
    ) async {
      await pump(tester, view);

      await tester.tap(find.byKey(MeetingsBarHeaderKeys.recordAttendance));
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

  for (final (description, permissions, label) in [
    (
      'who may record persons is offered to record attendance',
      {UserPermission.readAllData, UserPermission.recordAllAttendance},
      'تسجيل الحضور',
    ),
    (
      'who may record servants only is offered to view the attendance of '
          'persons',
      {UserPermission.readAllData, UserPermission.recordAllServantsAttendance},
      'عرض الحضور',
    ),
    (
      'without a recording right is offered to view attendance',
      {UserPermission.readAllData},
      'عرض الحضور',
    ),
  ]) {
    testWidgets('a servant $description', (tester) async {
      signInWith(permissions);

      await pump(tester, OwnerMeetingsView.ofService(service));

      expect(
        tester
            .widget<Text>(find.byKey(MeetingsBarAttendanceButtonKeys.label))
            .data,
        label,
      );
    });
  }
}
