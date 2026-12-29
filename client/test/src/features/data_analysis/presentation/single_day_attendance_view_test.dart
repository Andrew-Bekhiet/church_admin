import 'package:church_admin/church_admin.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';
import '../../../shown_texts.dart';
import '../../../utils.dart';

void main() {
  final day = DateTime(2026, 7, 12);
  late RecordingAnalyticsProvider analytics;

  setUp(() {
    analytics = RecordingAnalyticsProvider();
    initGlobalProviderContainer([
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([analytics], FakeLoggingService()),
      ),
    ]);
  });

  tearDown(defaultTearDown);

  SingleDayRosterMember member(
    String personId, {
    int? studyYearId,
    Gender gender = Gender.any,
    String? studyYearName,
    bool attended = false,
  }) => SingleDayRosterMember(
    personId: personId,
    studyYearId: studyYearId,
    gender: gender,
    studyYearName: studyYearName,
    attended: attended,
  );

  MeetingAttendanceSummary summary({required int totalCount}) =>
      MeetingAttendanceSummary(
        meeting: const Meeting(
          id: 'm1',
          name: 'اجتماع',
          audience: MeetingAudience.onlyPersons,
          isArchived: false,
        ),
        days: [
          if (totalCount > 0)
            MeetingDay(
              day: day,
              personsCount: totalCount,
              servantsCount: 0,
              totalCount: totalCount,
            ),
        ],
      );

  Future<void> pumpView(
    WidgetTester tester,
    SingleDayMeetingsAttendanceAnalysis analysis,
  ) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: SingleDayAttendanceView(analysis: analysis),
        ),
      ),
    ),
  );

  testWidgets(
    'shows the KPIs of the day and the attendance of its persons',
    (tester) async {
      final analysis = SingleDayMeetingsAttendanceAnalysis(
        title: 'خدمة',
        wholeScopeServantsLabel: WholeScope.service.servantsLabel,
        rosterMembers: [
          member(
            'p1',
            studyYearId: 1,
            gender: Gender.male,
            studyYearName: 'أولى',
            attended: true,
          ),
          member(
            'p2',
            studyYearId: 1,
            gender: Gender.male,
            studyYearName: 'أولى',
          ),
          member(
            'p3',
            studyYearId: 2,
            gender: Gender.female,
            studyYearName: 'ثانية',
            attended: true,
          ),
          member(
            'p4',
            studyYearId: 2,
            gender: Gender.female,
            studyYearName: 'ثانية',
          ),
        ],
        meetings: [summary(totalCount: 2)],
      );

      await pumpView(tester, analysis);

      expect(find.byType(SingleDayKpisSummaryGrid), findsOne);
      expect(
        find.byKey(
          SingleDayAttendanceViewKeys.breakdownFor(
            AttendanceRosterAudienceView.persons,
          ),
        ),
        findsOne,
      );
      expect(find.byType(MeetingAttendanceTrendChart), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('two classes of the same name are both listed', (tester) async {
    final analysis = SingleDayMeetingsAttendanceAnalysis(
      title: 'خدمة',
      wholeScopeServantsLabel: WholeScope.service.servantsLabel,
      rosterMembers: [member('p1', studyYearId: 1, attended: true)],
      classes: [
        for (final id in ['c1', 'c2'])
          Class(id: id, name: 'فصل', serviceStudyYear: 1),
      ],
      meetings: [summary(totalCount: 1)],
    );
    await pumpView(tester, analysis);

    await tester.tap(find.byKey(AttendanceBreakdownCardKeys.header));
    await tester.pumpAndSettle();

    expect(find.byKey(AttendanceBreakdownCardKeys.rowFor(0)), findsOne);
    expect(find.byKey(AttendanceBreakdownCardKeys.rowFor(1)), findsOne);
  });

  testWidgets(
    'a roster day with zero recorded attendance still shows the 0% KPIs',
    (tester) async {
      final analysis = SingleDayMeetingsAttendanceAnalysis(
        title: 'خدمة',
        wholeScopeServantsLabel: WholeScope.service.servantsLabel,
        rosterMembers: [
          member('p1', studyYearId: 1, gender: Gender.male),
          member('p2', studyYearId: 1, gender: Gender.male),
        ],
        meetings: [summary(totalCount: 0)],
      );

      await pumpView(tester, analysis);

      expect(find.byType(SingleDayKpisSummaryGrid), findsOne);
      expect(
        tester.textIn(
          find.descendant(
            of: find.byKey(SingleDayKpisSummaryGridKeys.attendedTile),
            matching: find.byKey(AttendanceKpiTileKeys.caption),
          ),
        ),
        'من أصل 2',
      );
      expect(find.byKey(EmptyAttendanceMessageKeys.message), findsNothing);
    },
  );

  testWidgets(
    'shows the empty state only when roster and meetings are both empty',
    (tester) async {
      final analysis = SingleDayMeetingsAttendanceAnalysis(
        title: 'خدمة',
        wholeScopeServantsLabel: WholeScope.service.servantsLabel,
        rosterMembers: const [],
        meetings: const [],
      );

      await pumpView(tester, analysis);

      expect(
        tester.textIn(find.byKey(EmptyAttendanceMessageKeys.message)),
        'لا يوجد سجل حضور خلال هذه الفترة',
      );
      expect(find.byType(SingleDayKpisSummaryGrid), findsNothing);
    },
  );

  group('the servants of a day', () {
    final first = StudyYear(order: 1, name: 'أولى');
    final second = StudyYear(order: 2, name: 'ثانية');
    final servantsCard = find.byKey(
      SingleDayAttendanceViewKeys.breakdownFor(
        AttendanceRosterAudienceView.servants,
      ),
    );

    SingleDayRosterMember servant(
      String personId, {
      required List<StudyYear> serves,
      required bool attended,
    }) => SingleDayRosterMember(
      personId: personId,
      gender: Gender.male,
      attended: attended,
      asServant: true,
      servedStudyYears: serves,
    );

    SingleDayMeetingsAttendanceAnalysis analysisOf(
      List<SingleDayRosterMember> rosterMembers,
    ) => SingleDayMeetingsAttendanceAnalysis(
      title: 'خدمة',
      wholeScopeServantsLabel: WholeScope.service.servantsLabel,
      rosterMembers: rosterMembers,
      meetings: [summary(totalCount: 1)],
    );

    Finder rowAt(int index) => find.descendant(
      of: servantsCard,
      matching: find.byKey(AttendanceBreakdownCardKeys.rowFor(index)),
    );

    Finder inServantsCard(Key key) =>
        find.descendant(of: servantsCard, matching: find.byKey(key));

    testWidgets('are listed by served study year once their card is '
        'opened', (tester) async {
      await pumpView(
        tester,
        analysisOf([
          servant('both', serves: [first, second], attended: true),
          servant('second only', serves: [second], attended: false),
        ]),
      );
      expect(rowAt(0), findsNothing);

      await tester.tap(inServantsCard(AttendanceBreakdownCardKeys.header));
      await tester.pumpAndSettle();

      expect(tester.textsIn(rowAt(0)), contains(first.name));
      expect(tester.textsIn(rowAt(0)), contains('1 من 1'));
      expect(tester.textsIn(rowAt(1)), contains(second.name));
      expect(tester.textsIn(rowAt(1)), contains('1 من 2'));
    });

    testWidgets('have their total, each counted once, under the pie while the '
        'card is closed and at the end of the list while it is '
        'open', (tester) async {
      await pumpView(
        tester,
        analysisOf([
          servant('both', serves: [first, second], attended: true),
          servant('second only', serves: [second], attended: false),
        ]),
      );
      final underPie = inServantsCard(
        AttendanceBreakdownCardKeys.totalUnderPie,
      );
      final lastLine = inServantsCard(AttendanceBreakdownCardKeys.totalLine);
      final header = inServantsCard(AttendanceBreakdownCardKeys.header);

      expect(tester.textsIn(underPie), contains('1 من 2'));
      expect(lastLine, findsNothing);

      await tester.tap(header);
      await tester.pumpAndSettle();
      expect(underPie, findsNothing);
      expect(tester.textsIn(lastLine), contains('1 من 2'));

      await tester.tap(header);
      await tester.pumpAndSettle();
      expect(tester.textsIn(underPie), contains('1 من 2'));
      expect(lastLine, findsNothing);
    });

    testWidgets('opening and closing their card reports which audience it is '
        'of', (tester) async {
      await pumpView(
        tester,
        analysisOf([
          servant('first', serves: [first], attended: true),
          servant('second', serves: [second], attended: true),
        ]),
      );
      final header = inServantsCard(AttendanceBreakdownCardKeys.header);

      await tester.tap(header);
      await tester.pumpAndSettle();
      await tester.tap(header);
      await tester.pumpAndSettle();

      expect(
        [
          for (final event
              in analytics.trackedEventsOf<AnalysisBreakdownToggle>())
            (event.audience, isExpanded: event.isExpanded),
        ],
        [
          (AttendanceRosterAudienceView.servants, isExpanded: true),
          (AttendanceRosterAudienceView.servants, isExpanded: false),
        ],
      );
    });

    testWidgets('have their total read out by a screen reader, closed and '
        'open', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpView(
        tester,
        analysisOf([
          servant('first', serves: [first], attended: true),
          servant('second', serves: [second], attended: true),
          servant('absent', serves: [second], attended: false),
        ]),
      );
      final total = find.semantics.byLabel(RegExp('2 من 3'));

      expect(total, findsOne);

      await tester.tap(inServantsCard(AttendanceBreakdownCardKeys.header));
      await tester.pumpAndSettle();

      expect(total, findsOne);
      semantics.dispose();
    });

    testWidgets('are all listed when they serve more study years than there '
        'are row colours', (tester) async {
      final studyYears = [
        for (int order = 1; order <= 8; order++)
          StudyYear(order: order, name: 'سنة $order'),
      ];
      await pumpView(
        tester,
        analysisOf([
          for (final studyYear in studyYears)
            servant(studyYear.name, serves: [studyYear], attended: true),
        ]),
      );

      await tester.tap(inServantsCard(AttendanceBreakdownCardKeys.header));
      await tester.pumpAndSettle();

      for (final (index, studyYear) in studyYears.indexed) {
        expect(tester.textsIn(rowAt(index)), contains(studyYear.name));
      }
    });

    testWidgets('keep their card, with a pie of one empty ring, when none of '
        'them attended', (tester) async {
      await pumpView(
        tester,
        analysisOf([
          servant('first', serves: [first], attended: false),
          servant('second', serves: [second], attended: false),
        ]),
      );

      expect(
        tester.textsIn(
          inServantsCard(AttendanceBreakdownCardKeys.totalUnderPie),
        ),
        contains('0 من 2'),
      );
      expect(
        tester
            .widget<PieChart>(
              find.descendant(
                of: servantsCard,
                matching: find.byType(PieChart),
              ),
            )
            .data
            .sections,
        hasLength(1),
      );
    });
  });
}
