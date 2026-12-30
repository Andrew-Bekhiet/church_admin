import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_summary_tile.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_button.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_header.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';

void main() {
  const sundaySchool = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: Service(
      id: 'service-1',
      name: 'خدمة ابتدائي',
      defaultMeetingId: 'meeting-1',
    ),
  );
  final fourthGradeBoys = Meeting(
    id: 'meeting-2',
    name: 'اجتماع رابعة ابتدائي',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    studyYear: StudyYear(order: 4, name: 'رابعة ابتدائي'),
    serviceGender: Gender.male,
    service: sundaySchool.service,
  );
  final summerClub = sundaySchool.copyWith(
    id: 'meeting-3',
    name: 'النادي الصيفي',
    isArchived: true,
  );
  final onFridayMorning = sundaySchool.copyWith(
    autoAttendanceWeekday: DateTime.friday,
    autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
    autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 30),
  );

  Future<({List<Meeting> attendanceOpened, List<Meeting> tapped})> pumpBar(
    WidgetTester tester,
    List<Meeting>? meetings, {
    Meeting? attendanceMeeting,
    TextScaler? textScaler,
    VoidCallback? onAddMeeting,
  }) async {
    final attendanceOpened = <Meeting>[];
    final tapped = <Meeting>[];
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: SingleChildScrollView(
              child: MeetingsBar(
                meetings: meetings,
                attendanceMeeting: attendanceMeeting,
                canRecordAttendance: true,
                onOpenAttendance: attendanceOpened.add,
                onOpenStatistics: () {},
                onOpenList: ({required isArchived}) {},
                onMeetingTap: tapped.add,
                onAddMeeting: onAddMeeting,
              ),
            ),
          ),
        ),
      ),
    );

    return (attendanceOpened: attendanceOpened, tapped: tapped);
  }

  Future<void> openList(WidgetTester tester) async {
    await tester.tap(find.byKey(MeetingsBarHeaderKeys.meetings));
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data!;

  testWidgets('tapping a listed meeting opens that meeting', (tester) async {
    final opened = await pumpBar(tester, [sundaySchool, fourthGradeBoys]);
    await openList(tester);

    await tester.tap(
      find.byKey(MeetingSummaryTileKeys.selfFor(fourthGradeBoys.id)),
    );

    expect(opened.tapped, [fourthGradeBoys]);
  });

  testWidgets('archived meetings can be listed when no meeting is active', (
    tester,
  ) async {
    await pumpBar(tester, [summerClub]);

    expect(find.byKey(MeetingsBarHeaderKeys.meetings), findsOneWidget);
  });

  testWidgets('a viewer who can see no meeting is told nothing about them', (
    tester,
  ) async {
    await pumpBar(tester, const []);

    expect(find.byKey(MeetingsBarHeaderKeys.statistics), findsOneWidget);
    expect(find.byKey(MeetingsBarHeaderKeys.meetings), findsNothing);
  });

  testWidgets('someone who may not add a meeting is not offered to', (
    tester,
  ) async {
    await pumpBar(tester, [sundaySchool]);
    await openList(tester);

    expect(
      find.byKey(MeetingSummaryTileKeys.selfFor(sundaySchool.id)),
      findsOneWidget,
    );
    expect(find.byKey(MeetingsBarListKeys.addButton), findsNothing);
  });

  testWidgets('someone who may add a meeting can add the first one', (
    tester,
  ) async {
    bool addWasRequested = false;
    await pumpBar(tester, const [], onAddMeeting: () => addWasRequested = true);
    await openList(tester);

    await tester.tap(find.byKey(MeetingsBarListKeys.addButton));

    expect(addWasRequested, isTrue);
  });

  testWidgets('attendance can be opened before the list of meetings loads', (
    tester,
  ) async {
    final opened = await pumpBar(
      tester,
      null,
      attendanceMeeting: sundaySchool,
    );
    await openList(tester);
    expect(
      find.byKey(MeetingSummaryTileKeys.selfFor(sundaySchool.id)),
      findsNothing,
    );

    await tester.tap(find.byKey(MeetingsBarHeaderKeys.attendance));

    expect(opened.attendanceOpened, [sundaySchool]);
  });

  testWidgets('only the default meeting carries the default badge', (
    tester,
  ) async {
    await pumpBar(tester, [fourthGradeBoys, sundaySchool]);
    await openList(tester);

    expect(
      find.byKey(MeetingSummaryTileKeys.defaultBadgeFor(sundaySchool.id)),
      findsOneWidget,
    );
    expect(
      find.byKey(MeetingSummaryTileKeys.defaultBadgeFor(fourthGradeBoys.id)),
      findsNothing,
    );
  });

  testWidgets('an archived meeting is listed only once its own list opens', (
    tester,
  ) async {
    final archivedTile = find.byKey(
      MeetingSummaryTileKeys.selfFor(summerClub.id),
    );
    await pumpBar(tester, [sundaySchool, summerClub]);
    await openList(tester);
    expect(archivedTile, findsNothing);

    await tester.tap(find.byKey(MeetingsBarListKeys.archivedHeader));
    await tester.pumpAndSettle();

    expect(archivedTile, findsOneWidget);
  });

  testWidgets('archived meetings are left out of the count', (tester) async {
    await pumpBar(tester, [sundaySchool, fourthGradeBoys, summerClub]);

    expect(
      tester
          .widget<MeetingsBarButton>(find.byKey(MeetingsBarHeaderKeys.meetings))
          .label,
      contains('٢'),
    );
  });

  testWidgets('a meeting says who attends it, down to year and gender', (
    tester,
  ) async {
    await pumpBar(tester, [fourthGradeBoys]);
    await openList(tester);

    expect(
      textOf(
        tester,
        MeetingSummaryTileKeys.whoAttendsFor(fourthGradeBoys.id),
      ),
      'المخدومين فقط • رابعة ابتدائي • بنين',
    );
  });

  testWidgets('a meeting with automatic attendance says when to punch', (
    tester,
  ) async {
    await pumpBar(tester, [onFridayMorning]);
    await openList(tester);

    expect(
      textOf(
        tester,
        MeetingSummaryTileKeys.punchTimesFor(onFridayMorning.id),
      ),
      'الجمعة، من ٩:٠٠ ص إلى ١١:٣٠ ص',
    );
  });

  testWidgets('an archived meeting shows no punch times', (tester) async {
    final archived = onFridayMorning.copyWith(isArchived: true);
    await pumpBar(tester, [archived]);
    await openList(tester);
    await tester.tap(find.byKey(MeetingsBarListKeys.archivedHeader));
    await tester.pumpAndSettle();

    expect(
      find.byKey(MeetingSummaryTileKeys.whoAttendsFor(archived.id)),
      findsOneWidget,
    );
    expect(
      find.byKey(MeetingSummaryTileKeys.punchTimesFor(archived.id)),
      findsNothing,
    );
  });

  testWidgets('an open list is still open after scrolling it away and back', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: ListView(
          children: [
            MeetingsBar(
              meetings: const [sundaySchool],
              attendanceMeeting: null,
              canRecordAttendance: false,
              onOpenAttendance: (_) {},
              onOpenStatistics: () {},
              onOpenList: ({required isArchived}) {},
              onMeetingTap: (_) {},
            ),
            const SizedBox(height: 5000),
          ],
        ),
      ),
    );
    await openList(tester);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;

    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.byType(MeetingsBar), findsNothing);
    position.jumpTo(0);
    await tester.pumpAndSettle();

    expect(find.byType(MeetingsBarList), findsOneWidget);
  });

  testWidgets('an open list closes when its last meeting goes', (tester) async {
    await pumpBar(tester, [sundaySchool]);
    await openList(tester);

    await pumpBar(tester, const [], attendanceMeeting: sundaySchool);
    await tester.pumpAndSettle();

    expect(find.byType(MeetingsBarList), findsNothing);
  });

  testWidgets(
    'text that Android enlarges to double moves recording to its own row',
    (tester) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await pumpBar(
        tester,
        [sundaySchool],
        attendanceMeeting: sundaySchool,
        textScaler: const _DoubledSmallTextScaler(),
      );

      expect(
        tester.getBottomLeft(find.byKey(MeetingsBarHeaderKeys.attendance)).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byKey(MeetingsBarHeaderKeys.statistics)).dy,
        ),
      );
    },
  );

  testWidgets('a long meeting name at double text size fits a narrow phone', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final longNamed = sundaySchool.copyWith(
      name: 'اجتماع الشهيد العظيم مار جرجس لإعداد شمامسة المرحلة الابتدائية',
    );
    await pumpBar(tester, [longNamed], attendanceMeeting: longNamed);
    await openList(tester);

    expect(tester.takeException(), isNull);
  });
}

class _DoubledSmallTextScaler extends TextScaler {
  static const double _largestDoubledSize = 18;

  @override
  double get textScaleFactor => 2;

  const _DoubledSmallTextScaler();

  @override
  double scale(double fontSize) => fontSize <= _largestDoubledSize
      ? fontSize * 2
      : fontSize + _largestDoubledSize;
}
