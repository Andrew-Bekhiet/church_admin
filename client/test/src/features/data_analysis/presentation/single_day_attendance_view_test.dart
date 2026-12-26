import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final day = DateTime(2026, 7, 12);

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
        demographics: [
          if (totalCount > 0)
            MeetingDayDemographicCounts(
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
        wholeScopeServants: WholeScopeServants.ofService,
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
      wholeScopeServants: WholeScopeServants.ofService,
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
        wholeScopeServants: WholeScopeServants.ofService,
        rosterMembers: [
          member('p1', studyYearId: 1, gender: Gender.male),
          member('p2', studyYearId: 1, gender: Gender.male),
        ],
        meetings: [summary(totalCount: 0)],
      );

      await pumpView(tester, analysis);

      expect(find.byType(SingleDayKpisSummaryGrid), findsOne);
      expect(find.text('من أصل 2'), findsOne);
      expect(find.text('لا يوجد سجل حضور خلال هذه الفترة'), findsNothing);
    },
  );

  testWidgets(
    'shows the empty state only when roster and meetings are both empty',
    (tester) async {
      final analysis = SingleDayMeetingsAttendanceAnalysis(
        title: 'خدمة',
        wholeScopeServants: WholeScopeServants.ofService,
        rosterMembers: const [],
        meetings: const [],
      );

      await pumpView(tester, analysis);

      expect(find.text('لا يوجد سجل حضور خلال هذه الفترة'), findsOne);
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
      wholeScopeServants: WholeScopeServants.ofService,
      rosterMembers: rosterMembers,
      meetings: [summary(totalCount: 1)],
    );

    Finder rowAt(int index) => find.descendant(
      of: servantsCard,
      matching: find.byKey(AttendanceBreakdownCardKeys.rowFor(index)),
    );

    Finder textIn(Finder parent, String text) =>
        find.descendant(of: parent, matching: find.text(text));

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

      expect(textIn(rowAt(0), first.name), findsOne);
      expect(textIn(rowAt(0), '1 من 1'), findsOne);
      expect(textIn(rowAt(1), second.name), findsOne);
      expect(textIn(rowAt(1), '1 من 2'), findsOne);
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

      expect(textIn(underPie, '1 من 2'), findsOne);
      expect(lastLine, findsNothing);

      await tester.tap(header);
      await tester.pumpAndSettle();
      expect(underPie, findsNothing);
      expect(textIn(lastLine, '1 من 2'), findsOne);

      await tester.tap(header);
      await tester.pumpAndSettle();
      expect(textIn(underPie, '1 من 2'), findsOne);
      expect(lastLine, findsNothing);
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

    testWidgets('keep their card when none of them attended', (tester) async {
      await pumpView(
        tester,
        analysisOf([
          servant('first', serves: [first], attended: false),
          servant('second', serves: [second], attended: false),
        ]),
      );

      expect(
        textIn(
          inServantsCard(AttendanceBreakdownCardKeys.totalUnderPie),
          '0 من 2',
        ),
        findsOne,
      );
    });
  });
}
