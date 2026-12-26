import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_groups_dao.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/fake_services_dao.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_meetings_dao.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

void main() {
  const primary = Service(
    id: 'service-1',
    name: 'خدمة ابتدائي',
    defaultMeetingId: 'meeting-1',
  );
  const sundaySchool = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: primary,
  );
  final onFridayMorning = sundaySchool.copyWith(
    autoAttendanceWeekday: DateTime.friday,
    autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
    autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 30),
  );

  late StreamController<Meeting?> server;
  late User currentUser;

  setUp(() {
    server = StreamController.broadcast();
    currentUser = const User(uid: 'user-1', name: 'خادم');
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenAnswer((_) => currentUser);
    final meetings = MockMeetingsDAO();
    when(
      () => meetings.streamSingleById(id: sundaySchool.id),
    ).thenAnswer((_) => server.stream);
    final database = MockDatabaseService();
    when(() => database.meetings).thenReturn(meetings);
    when(() => database.services).thenReturn(FakeServicesDAO());
    when(() => database.groups).thenReturn(FakeGroupsDAO());
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      databaseServiceProvider.overrideWithValue(database),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService(const [], FakeLoggingService()),
      ),
    ]);
  });
  tearDown(() async {
    await server.close();
    defaultTearDown();
  });

  Future<void> pump(WidgetTester tester, {Meeting? openedFrom}) async {
    tester.view
      ..physicalSize = const Size(1080, 4000)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: ViewMeetingScreen(
          meetingId: sundaySchool.id,
          meeting: openedFrom,
        ),
      ),
    );
  }

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data!;

  String factOf(WidgetTester tester, Key key) =>
      tester.widget<MeetingFact>(find.byKey(key)).value;

  String autoAttendanceOf(WidgetTester tester) => tester
      .widget<MeetingSetting>(
        find.byKey(MeetingRecordingCardKeys.autoAttendance),
      )
      .value;

  testWidgets('a meeting renamed on the server is renamed on its open page', (
    tester,
  ) async {
    final renamed = sundaySchool.copyWith(name: 'اجتماع الجمعة');
    await pump(tester, openedFrom: sundaySchool);

    server.add(renamed);
    await tester.pumpAndSettle();

    expect(textOf(tester, ViewMeetingDetailsKeys.name), renamed.name);
  });

  testWidgets('a meeting the server does not return is reported missing', (
    tester,
  ) async {
    await pump(tester);

    server.add(null);
    await tester.pumpAndSettle();

    expect(find.byKey(ViewMeetingScreenKeys.notFound), findsOneWidget);
  });

  testWidgets('retrying after a failed load shows the meeting', (tester) async {
    await pump(tester);
    server.addError(StateError('offline'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ViewMeetingScreenKeys.retryButton));
    server.add(sundaySchool);
    await tester.pumpAndSettle();

    expect(textOf(tester, ViewMeetingDetailsKeys.name), sundaySchool.name);
  });

  testWidgets('someone who may not edit the meeting is not offered to', (
    tester,
  ) async {
    await pump(tester, openedFrom: sundaySchool);

    expect(find.byKey(ViewMeetingDetailsKeys.name), findsOneWidget);
    expect(find.byKey(ViewMeetingScreenKeys.editButton), findsNothing);
  });

  testWidgets('an editor may edit the meeting until it is archived', (
    tester,
  ) async {
    final editButton = find.byKey(ViewMeetingScreenKeys.editButton);
    currentUser = const User(
      uid: 'user-1',
      name: 'خادم',
      permissions: PermissionsSet.fromSet({
        UserPermission.readAllData,
        UserPermission.recordAllAttendance,
      }),
    );
    await pump(tester, openedFrom: sundaySchool);
    expect(editButton, findsOneWidget);

    server.add(sundaySchool.copyWith(isArchived: true));
    await tester.pumpAndSettle();
    expect(editButton, findsNothing);
  });

  testWidgets('a page says the meeting is archived once it is', (tester) async {
    final archivedNotice = find.byKey(ViewMeetingDetailsKeys.archivedNotice);
    await pump(tester, openedFrom: sundaySchool);
    expect(archivedNotice, findsNothing);

    server.add(sundaySchool.copyWith(isArchived: true));
    await tester.pumpAndSettle();

    expect(archivedNotice, findsOneWidget);
  });

  testWidgets('only the default meeting is marked as the default', (
    tester,
  ) async {
    final badge = find.byKey(ViewMeetingDetailsKeys.defaultBadge);
    await pump(tester, openedFrom: sundaySchool);
    expect(badge, findsOneWidget);

    server.add(
      sundaySchool.copyWith(
        service: primary.copyWith(defaultMeetingId: 'meeting-2'),
      ),
    );
    await tester.pumpAndSettle();

    expect(badge, findsNothing);
  });

  testWidgets("a service's meeting shows the year and gender it is for", (
    tester,
  ) async {
    final fourthGradeGirls = sundaySchool.copyWith(
      studyYear: StudyYear(order: 4, name: 'رابعة ابتدائي'),
      serviceGender: Gender.female,
    );
    await pump(tester, openedFrom: fourthGradeGirls);

    expect(
      (
        factOf(tester, MeetingFactsCardKeys.studyYear),
        factOf(tester, MeetingFactsCardKeys.gender),
      ),
      (fourthGradeGirls.studyYear?.name, Gender.female.groupLabel),
    );
  });

  testWidgets("a group's meeting has no year or gender to show", (
    tester,
  ) async {
    await pump(
      tester,
      openedFrom: const Meeting(
        id: 'meeting-1',
        name: 'تدريب الكورال',
        audience: MeetingAudience.onlyPersons,
        isArchived: false,
        group: Group(id: 'group-1', name: 'كورال'),
      ),
    );

    expect(find.byKey(MeetingFactsCardKeys.audience), findsOneWidget);
    expect(find.byKey(MeetingFactsCardKeys.studyYear), findsNothing);
    expect(find.byKey(MeetingFactsCardKeys.gender), findsNothing);
  });

  testWidgets('a meeting without a schedule shows no punch windows', (
    tester,
  ) async {
    await pump(tester, openedFrom: sundaySchool);

    expect(
      find.byKey(MeetingRecordingCardKeys.autoAttendance),
      findsOneWidget,
    );
    expect(find.byKey(MeetingRecordingCardKeys.attendanceWindow), findsNothing);
  });

  testWidgets('a scheduled meeting shows its weekday and punch windows', (
    tester,
  ) async {
    final scheduled = onFridayMorning.copyWith(
      autoCommunionStartTime: const TimeOfDay(hour: 7, minute: 0),
      autoCommunionEndTime: const TimeOfDay(hour: 8, minute: 45),
    );
    await pump(tester, openedFrom: scheduled);

    expect(autoAttendanceOf(tester), contains('الجمعة'));
    expect(
      (
        factOf(tester, MeetingRecordingCardKeys.attendanceWindow),
        factOf(tester, MeetingRecordingCardKeys.communionWindow),
      ),
      ('من ٩:٠٠ ص إلى ١١:٣٠ ص', 'من ٧:٠٠ ص إلى ٨:٤٥ ص'),
    );
  });

  testWidgets(
    'whether fingerprints record servants is shown only where they attend',
    (tester) async {
      final recordsServants = find.byKey(
        MeetingRecordingCardKeys.recordsServants,
      );
      await pump(tester, openedFrom: onFridayMorning);
      expect(recordsServants, findsOneWidget);

      server.add(
        onFridayMorning.copyWith(audience: MeetingAudience.onlyPersons),
      );
      await tester.pumpAndSettle();

      expect(recordsServants, findsNothing);
    },
  );

  testWidgets('long names at double text size fit a narrow phone', (
    tester,
  ) async {
    const longName =
        'الشهيد العظيم مار جرجس لإعداد شمامسة المرحلة الابتدائية والكورال';
    await pump(
      tester,
      openedFrom: onFridayMorning.copyWith(
        name: 'اجتماع $longName',
        service: primary.copyWith(name: 'خدمة $longName'),
      ),
    );
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
