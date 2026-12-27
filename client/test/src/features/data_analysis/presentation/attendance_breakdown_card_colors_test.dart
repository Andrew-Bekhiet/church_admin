import 'package:church_admin/church_admin.dart';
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
          isDarkOverride: isDark,
          greatFeastThemeOverride: greatFeastTheme,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: AttendanceBreakdownCard(
                breakdown: AttendanceBreakdown(
                  audience: AttendanceRosterAudienceView.servants,
                  counts: AttendanceCounts(attended: 1, expected: 1),
                  rows: [
                    AttendanceBreakdownRow(
                      name: 'أولى',
                      counts: AttendanceCounts(attended: 1, expected: 1),
                    ),
                  ],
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
