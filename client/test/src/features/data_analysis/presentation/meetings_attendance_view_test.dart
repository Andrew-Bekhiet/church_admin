import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/data/models/meeting_day_demographic_counts.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/empty_attendance_message.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/meeting_attendance_trend_chart.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/meeting_breakdown_tile.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/meeting_kpis_summary_grid.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/meetings_attendance_view.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shown_texts.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('ar-EG');
  });

  const meeting = Meeting(
    id: 'm1',
    name: 'اجتماع',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );

  MeetingAttendanceSummary summary(List<DateTime> days) =>
      MeetingAttendanceSummary(
        meeting: meeting,
        demographics: [
          for (final day in days)
            MeetingDayDemographicCounts(
              day: day,
              personsCount: 2,
              servantsCount: 0,
              totalCount: 2,
            ),
        ],
      );

  Future<void> pumpView(
    WidgetTester tester,
    MeetingsAttendanceAnalysis analysis,
  ) => tester.pumpWidget(
    TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MeetingsAttendanceView(analysis: analysis),
          ),
        ),
      ),
    ),
  );

  testWidgets(
    'range analysis renders the range KPIs and trend chart',
    (tester) async {
      final analysis = MeetingsAttendanceAnalysis(
        title: 'خدمة',
        meetings: [
          summary([DateTime(2026, 7, 5), DateTime(2026, 7, 12)]),
        ],
      );

      await pumpView(tester, analysis);

      expect(find.byType(MeetingKpisSummaryGrid), findsOne);
      expect(find.byType(MeetingAttendanceTrendChart), findsOne);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'range analysis with no held days shows the empty state',
    (tester) async {
      final analysis = MeetingsAttendanceAnalysis(
        title: 'خدمة',
        meetings: [summary(const [])],
      );

      await pumpView(tester, analysis);

      expect(
        tester.textIn(find.byKey(EmptyAttendanceMessageKeys.message)),
        'لا يوجد سجل حضور خلال هذه الفترة',
      );
      expect(find.byType(MeetingKpisSummaryGrid), findsNothing);
    },
  );

  testWidgets(
    'range analysis with several meetings renders a breakdown tile each',
    (tester) async {
      final analysis = MeetingsAttendanceAnalysis(
        title: 'خدمة',
        meetings: [
          summary([DateTime(2026, 7, 5)]),
          MeetingAttendanceSummary(
            meeting: const Meeting(
              id: 'm2',
              name: 'اجتماع آخر',
              audience: MeetingAudience.onlyPersons,
              isArchived: false,
            ),
            demographics: [
              MeetingDayDemographicCounts(
                day: DateTime(2026, 7, 5),
                personsCount: 1,
                servantsCount: 0,
                totalCount: 1,
              ),
            ],
          ),
        ],
      );

      await pumpView(tester, analysis);

      expect(find.byType(MeetingBreakdownTile), findsNWidgets(2));
    },
  );
}
