import 'package:church_admin/church_admin.dart';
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

  Future<({List<Meeting> opened, List<Meeting> recorded})> pumpBar(
    WidgetTester tester,
    List<Meeting>? meetings, {
    Meeting? defaultMeeting,
    TextScaler? textScaler,
    VoidCallback? onAddMeeting,
  }) async {
    final opened = <Meeting>[];
    final recorded = <Meeting>[];
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: SingleChildScrollView(
              child: MeetingsBar(
                meetings: meetings,
                defaultMeeting: defaultMeeting,
                mayRecordAttendanceOf: (_) => true,
                onOpenAttendance: recorded.add,
                onOpenStatistics: () {},
                onMeetingTap: opened.add,
                onAddMeeting: onAddMeeting,
              ),
            ),
          ),
        ),
      ),
    );

    return (opened: opened, recorded: recorded);
  }

  Future<void> openList(WidgetTester tester) async {
    await tester.tap(find.byKey(MeetingsBarHeaderKeys.meetings));
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data!;

  testWidgets('tapping a listed meeting opens that meeting', (tester) async {
    final taps = await pumpBar(tester, [sundaySchool, fourthGradeBoys]);
    await openList(tester);

    await tester.tap(
      find.byKey(MeetingSummaryTileKeys.selfFor(fourthGradeBoys.id)),
    );

    expect(taps.opened, [fourthGradeBoys]);
  });

  for (final (description, defaultMeeting, target) in [
    ('the default meeting', sundaySchool, sundaySchool),
    (
      'the first active meeting when there is no default',
      null,
      fourthGradeBoys,
    ),
    (
      'the first active meeting when the default is archived',
      summerClub,
      fourthGradeBoys,
    ),
  ]) {
    testWidgets('recording attendance goes to $description', (tester) async {
      final taps = await pumpBar(
        tester,
        [summerClub, fourthGradeBoys, sundaySchool],
        defaultMeeting: defaultMeeting,
      );

      await tester.tap(find.byKey(MeetingsBarHeaderKeys.recordAttendance));

      expect(taps.recorded, [target]);
      expect(
        textOf(tester, MeetingsBarAttendanceButtonKeys.meetingName),
        target.name,
      );
    });
  }

  testWidgets('without an active meeting there is no attendance to record, '
      'and the archived ones can still be listed', (tester) async {
    await pumpBar(tester, [summerClub]);

    expect(find.byKey(MeetingsBarHeaderKeys.recordAttendance), findsNothing);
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
    bool isAdding = false;
    await pumpBar(tester, const [], onAddMeeting: () => isAdding = true);
    await openList(tester);

    await tester.tap(find.byKey(MeetingsBarListKeys.addButton));

    expect(isAdding, isTrue);
  });

  testWidgets('the default meeting can be recorded before the list loads', (
    tester,
  ) async {
    final taps = await pumpBar(tester, null, defaultMeeting: sundaySchool);
    await openList(tester);
    expect(
      find.byKey(MeetingSummaryTileKeys.selfFor(sundaySchool.id)),
      findsNothing,
    );

    await tester.tap(find.byKey(MeetingsBarHeaderKeys.recordAttendance));

    expect(taps.recorded, [sundaySchool]);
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
          .widget<MeetingsBarPart>(find.byKey(MeetingsBarHeaderKeys.meetings))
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

  testWidgets('an open list closes when its last meeting goes', (tester) async {
    await pumpBar(tester, [sundaySchool]);
    await openList(tester);

    await pumpBar(tester, const [], defaultMeeting: sundaySchool);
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
        textScaler: const _DoubledSmallTextScaler(),
      );

      expect(
        tester
            .getBottomLeft(find.byKey(MeetingsBarHeaderKeys.recordAttendance))
            .dy,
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

    await pumpBar(tester, [
      sundaySchool.copyWith(
        name: 'اجتماع الشهيد العظيم مار جرجس لإعداد شمامسة المرحلة الابتدائية',
      ),
    ]);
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
