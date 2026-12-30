import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown_row.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_counts.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/study_year_servants_attendance.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_breakdown_card.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_breakdown_row_tile.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';
import '../../../utils.dart';

void main() {
  const firstLightColor = Color(0xFF995E1E);
  const firstDarkColor = Color(0xFFC97B36);
  final ordinaryDay = DateTime(2026, 7, 12);
  final dayOfHolyWeek = DateTime(2026, 4, 8);
  final dayOfPentecost = DateTime(2026, 4, 20);

  setUp(
    () => initGlobalProviderContainer([
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([RecordingAnalyticsProvider()], FakeLoggingService()),
      ),
    ]),
  );

  tearDown(defaultTearDown);

  for (final (described, isDark, greatFeastTheme, today, expectedColor) in [
    ('the light theme', false, false, ordinaryDay, firstLightColor),
    ('the dark theme', true, false, ordinaryDay, firstDarkColor),
    (
      'the dark theme of Holy Week, whatever the user chose',
      false,
      true,
      dayOfHolyWeek,
      firstDarkColor,
    ),
    (
      'the light theme of Pentecost, whatever the user chose',
      true,
      true,
      dayOfPentecost,
      firstLightColor,
    ),
  ]) {
    testWidgets('a row of servants has the colour made for $described', (
      tester,
    ) async {
      final theme = withClock(
        Clock.fixed(today),
        () => ThemingService.getDefault(
          isDark: isDark,
          greatFeastTheme: greatFeastTheme,
        ),
      );
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            theme: theme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: AttendanceBreakdownCard(
                  breakdown: AttendanceBreakdown(
                    audience: AttendanceRosterAudienceView.servants,
                    counts: const AttendanceCounts(attended: 1, expected: 1),
                    rows: [
                      ServantsAttendanceRow(
                        StudyYearServantsAttendance(
                          studyYear: StudyYear(order: 1, name: 'أولى'),
                          servants: const [
                            SingleDayRosterMember(
                              personId: 'servant',
                              attended: true,
                              asServant: true,
                            ),
                          ],
                        ),
                        wholeScope: WholeScope.service,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(AttendanceBreakdownCardKeys.header));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<AttendanceBreakdownRowTile>(
              find.byKey(AttendanceBreakdownCardKeys.rowFor(0)),
            )
            .color,
        expectedColor,
      );
    });
  }
}
