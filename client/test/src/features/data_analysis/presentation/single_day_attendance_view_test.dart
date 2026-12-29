import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/data/models/meeting_day_demographic_counts.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_kpi_tile.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/class_attendance_pie_chart.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/empty_attendance_message.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/meeting_attendance_trend_chart.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/single_day_attendance_view.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/single_day_kpis_summary_grid.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shown_texts.dart';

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
    TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SingleDayAttendanceView(analysis: analysis),
          ),
        ),
      ),
    ),
  );

  testWidgets(
    'renders the single-day KPIs and pie chart',
    (tester) async {
      final analysis = SingleDayMeetingsAttendanceAnalysis(
        title: 'خدمة',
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
      expect(find.byType(ClassAttendancePieChart), findsOne);
      expect(find.byType(MeetingAttendanceTrendChart), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a roster day with zero recorded attendance still shows the 0% KPIs',
    (tester) async {
      final analysis = SingleDayMeetingsAttendanceAnalysis(
        title: 'خدمة',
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
        'من أصل ٢',
      );
      expect(find.byKey(EmptyAttendanceMessageKeys.message), findsNothing);
    },
  );

  testWidgets(
    'shows the empty state only when roster and meetings are both empty',
    (tester) async {
      final analysis = SingleDayMeetingsAttendanceAnalysis(
        title: 'خدمة',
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
}
