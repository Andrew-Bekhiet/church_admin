import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/custom_range_pick_outcome.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_range_selector_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../support/calendar_dialog_tester.dart';
import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';

void main() {
  group('choosing a custom period for the analysis', () {
    final shown = CustomDateTimeRangePreset(
      range: DateTimeRange(
        start: DateTime(2026, 2, 10),
        end: DateTime(2026, 2, 12),
      ),
    );
    late RecordingAnalyticsProvider analytics;
    late List<DateTimeRange> chosenRanges;

    setUpAll(() => initializeDateFormatting('ar-EG'));

    setUp(() {
      analytics = RecordingAnalyticsProvider();
      chosenRanges = [];
      initGlobalProviderContainer([
        analyticsServiceProvider.overrideWithValue(
          AnalyticsService([analytics], FakeLoggingService()),
        ),
      ]);
    });

    tearDown(defaultTearDown);

    Future<void> openCustomPeriod(WidgetTester tester) async {
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: AttendanceRangeSelectorTile(
                  preset: shown,
                  onChanged: (preset) => chosenRanges.add(preset.range),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(AttendanceRangeSelectorTileKeys.period));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(AttendanceRangeSelectorTileKeys.optionFor(shown)).last,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows and tracks one chosen day as a period of that day', (
      tester,
    ) async {
      await openCustomPeriod(tester);
      await tester.chooseDays([15]);
      await tester.confirmCalendar();

      final dayRange = DateTimeRange(
        start: DateTime(2026, 2, 15),
        end: DateTime(2026, 2, 15),
      );
      expect(chosenRanges, [dayRange]);
      expect(
        analytics.trackedEventsOf<AnalysisCustomRangePick>().single.outcome,
        isA<CustomRangePicked>().having(
          (picked) => picked.range,
          'range',
          dayRange,
        ),
      );
    });

    testWidgets('keeps the period and tracks the cancelling', (tester) async {
      await openCustomPeriod(tester);
      await tester.cancelCalendar();

      expect(chosenRanges, isEmpty);
      expect(
        analytics.trackedEventsOf<AnalysisCustomRangePick>().single.outcome,
        isA<CustomRangePickCancelled>(),
      );
    });
  });
}
