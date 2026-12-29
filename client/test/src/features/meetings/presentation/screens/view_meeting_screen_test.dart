import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/load_failed_view.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_meeting_details.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_meeting_screen.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_fact.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_fact_row.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_facts_card.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_recording_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_logging_service.dart';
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
  const choir = Group(id: 'group-1', name: 'كورال');
  const rehearsal = Meeting(
    id: 'meeting-1',
    name: 'تدريب الكورال',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    groupId: 'group-1',
    group: choir,
  );
  final onFridayMorning = sundaySchool.copyWith(
    autoAttendanceWeekday: DateTime.friday,
    autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
    autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 30),
  );

  late List<StreamController<Meeting?>> servers;

  setUp(() {
    servers = [];
    final meetings = MockMeetingsDAO();
    when(
      () => meetings.streamSingleById(id: sundaySchool.id),
    ).thenAnswer((_) {
      final server = StreamController<Meeting?>();
      servers.add(server);
      addTearDown(server.close);

      return server.stream;
    });
    final database = MockDatabaseService();
    when(() => database.meetings).thenReturn(meetings);
    initGlobalProviderContainer([
      databaseServiceProvider.overrideWithValue(database),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
    ]);
  });
  tearDown(defaultTearDown);

  Future<void> pumpViewMeetingScreenAtTestSize(
    WidgetTester tester, {
    Meeting? openedFrom,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 4000)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: ViewMeetingScreen(
          id: sundaySchool.id,
          meeting: openedFrom,
        ),
      ),
    );
  }

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data!;

  String shownValueIn(WidgetTester tester, Key fact, {required Key value}) =>
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(fact),
              matching: find.byKey(value),
            ),
          )
          .data!;

  String factOf(WidgetTester tester, Key key) =>
      shownValueIn(tester, key, value: MeetingFactKeys.value);

  String rowOf(WidgetTester tester, Key key) =>
      shownValueIn(tester, key, value: MeetingFactRowKeys.value);

  testWidgets('a meeting renamed on the server is renamed on its open page', (
    tester,
  ) async {
    final renamed = sundaySchool.copyWith(name: 'اجتماع الجمعة');
    await pumpViewMeetingScreenAtTestSize(tester, openedFrom: sundaySchool);

    servers.single.add(renamed);
    await tester.pumpAndSettle();

    expect(textOf(tester, ViewMeetingDetailsKeys.name), renamed.name);
  });

  testWidgets('a meeting the server does not return is reported missing', (
    tester,
  ) async {
    await pumpViewMeetingScreenAtTestSize(tester);

    servers.single.add(null);
    await tester.pumpAndSettle();

    expect(find.byKey(ViewMeetingScreenKeys.notFound), findsOneWidget);
  });

  testWidgets('retrying after a failed load shows the meeting', (tester) async {
    await pumpViewMeetingScreenAtTestSize(tester);
    servers.single.addError(StateError('offline'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(LoadFailedViewKeys.retryButton));
    final [_, afterRetry] = servers;
    afterRetry.add(sundaySchool);
    await tester.pumpAndSettle();

    expect(textOf(tester, ViewMeetingDetailsKeys.name), sundaySchool.name);
  });

  testWidgets('a page says the meeting is archived once it is', (tester) async {
    final archivedNotice = find.byKey(ViewMeetingDetailsKeys.archivedNotice);
    await pumpViewMeetingScreenAtTestSize(tester, openedFrom: sundaySchool);
    expect(archivedNotice, findsNothing);

    servers.single.add(sundaySchool.copyWith(isArchived: true));
    await tester.pumpAndSettle();

    expect(archivedNotice, findsOneWidget);
  });

  testWidgets('only the default meeting is marked as the default', (
    tester,
  ) async {
    final badge = find.byKey(ViewMeetingDetailsKeys.defaultBadge);
    await pumpViewMeetingScreenAtTestSize(tester, openedFrom: sundaySchool);
    expect(badge, findsOneWidget);

    servers.single.add(
      sundaySchool.copyWith(
        service: primary.copyWith(defaultMeetingId: 'meeting-2'),
      ),
    );
    await tester.pumpAndSettle();

    expect(badge, findsNothing);
  });

  testWidgets("a service's meeting shows its service and who attends it", (
    tester,
  ) async {
    await pumpViewMeetingScreenAtTestSize(tester, openedFrom: sundaySchool);

    expect(
      (
        factOf(tester, MeetingFactsCardKeys.owner),
        factOf(tester, MeetingFactsCardKeys.audience),
      ),
      (primary.name, 'المخدومين والخدام'),
    );
  });

  testWidgets("a service's meeting shows the year and gender it is for", (
    tester,
  ) async {
    final fourthGradeGirls = sundaySchool.copyWith(
      studyYear: StudyYear(order: 4, name: 'رابعة ابتدائي'),
      serviceGender: Gender.female,
    );
    await pumpViewMeetingScreenAtTestSize(tester, openedFrom: fourthGradeGirls);

    expect(
      (
        factOf(tester, MeetingFactsCardKeys.studyYear),
        factOf(tester, MeetingFactsCardKeys.gender),
      ),
      (fourthGradeGirls.studyYear?.name, 'بنات'),
    );
  });

  testWidgets("a group's meeting shows its group and who attends it, and has "
      'no year or gender to show', (tester) async {
    await pumpViewMeetingScreenAtTestSize(tester, openedFrom: rehearsal);

    expect(
      (
        factOf(tester, MeetingFactsCardKeys.owner),
        factOf(tester, MeetingFactsCardKeys.audience),
      ),
      (choir.name, 'المخدومين فقط'),
    );
    expect(find.byKey(MeetingFactsCardKeys.studyYear), findsNothing);
    expect(find.byKey(MeetingFactsCardKeys.gender), findsNothing);
  });

  testWidgets("a meeting whose group was deleted is still a group's meeting", (
    tester,
  ) async {
    await pumpViewMeetingScreenAtTestSize(tester, openedFrom: rehearsal);

    servers.single.add(
      Meeting(
        id: rehearsal.id,
        name: rehearsal.name,
        audience: rehearsal.audience,
        isArchived: false,
        groupId: choir.id,
      ),
    );
    await tester.pumpAndSettle();

    expect(factOf(tester, MeetingFactsCardKeys.owner), 'لا يوجد');
    expect(find.byKey(MeetingFactsCardKeys.studyYear), findsNothing);
    expect(find.byKey(MeetingFactsCardKeys.gender), findsNothing);
  });

  testWidgets('the page says whether communion and servants are recorded', (
    tester,
  ) async {
    (String, String) communionAndServants() => (
      rowOf(tester, MeetingRecordingCardKeys.showsCommunionCheckbox),
      rowOf(tester, MeetingRecordingCardKeys.recordsServants),
    );
    await pumpViewMeetingScreenAtTestSize(
      tester,
      openedFrom: onFridayMorning.copyWith(
        showKodasCheckbox: true,
        autoAttendanceRecordsServants: false,
      ),
    );
    expect(communionAndServants(), ('نعم', 'لا'));

    servers.single.add(
      onFridayMorning.copyWith(
        showKodasCheckbox: false,
        autoAttendanceRecordsServants: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(communionAndServants(), ('لا', 'نعم'));
  });

  testWidgets('a meeting without a schedule shows no punch windows', (
    tester,
  ) async {
    await pumpViewMeetingScreenAtTestSize(tester, openedFrom: sundaySchool);

    expect(
      rowOf(tester, MeetingRecordingCardKeys.autoAttendance),
      'غير مفعّل',
    );
    expect(find.byKey(MeetingRecordingCardKeys.attendanceWindow), findsNothing);
    expect(find.byKey(MeetingRecordingCardKeys.communionWindow), findsNothing);
  });

  testWidgets('a scheduled meeting shows its weekday and punch windows', (
    tester,
  ) async {
    final scheduled = onFridayMorning.copyWith(
      autoCommunionStartTime: const TimeOfDay(hour: 7, minute: 0),
      autoCommunionEndTime: const TimeOfDay(hour: 8, minute: 45),
    );
    await pumpViewMeetingScreenAtTestSize(tester, openedFrom: scheduled);

    expect(
      rowOf(tester, MeetingRecordingCardKeys.autoAttendance),
      contains('الجمعة'),
    );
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
      await pumpViewMeetingScreenAtTestSize(
        tester,
        openedFrom: onFridayMorning,
      );
      expect(recordsServants, findsOneWidget);

      servers.single.add(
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
    await pumpViewMeetingScreenAtTestSize(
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
