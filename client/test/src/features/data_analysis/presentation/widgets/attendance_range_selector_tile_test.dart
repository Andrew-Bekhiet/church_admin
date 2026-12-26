import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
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

    Future<MaterialLocalizations> openCustomPeriod(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttendanceRangeSelectorTile(
              preset: shown,
              onChanged: (preset) => chosenRanges.add(preset.range),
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

      return MaterialLocalizations.of(
        tester.element(find.byKey(AttendanceRangeSelectorTileKeys.period)),
      );
    }

    testWidgets('shows and tracks one chosen day as a period of that day', (
      tester,
    ) async {
      final localizations = await openCustomPeriod(tester);
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(localizations.okButtonLabel.toUpperCase()));
      await tester.pumpAndSettle();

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
      final localizations = await openCustomPeriod(tester);
      await tester.tap(
        find.text(localizations.cancelButtonLabel.toUpperCase()),
      );
      await tester.pumpAndSettle();

      expect(chosenRanges, isEmpty);
      expect(
        analytics.trackedEventsOf<AnalysisCustomRangePick>().single.outcome,
        isA<CustomRangePickCancelled>(),
      );
    });
  });
}
