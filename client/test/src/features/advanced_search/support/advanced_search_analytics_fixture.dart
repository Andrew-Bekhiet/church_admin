import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/presentation/controllers/advanced_search_controller.dart';
import 'package:fake_async/fake_async.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';

final class AdvancedSearchAnalyticsFixture {
  final analytics = RecordingAnalyticsProvider();

  int get queryEditCount =>
      analytics.trackedEventsOf<AdvancedSearchQueryEdit>().length;

  AdvancedSearchController createController() => AdvancedSearchController(
    analyticsService: AnalyticsService([analytics], FakeLoggingService()),
    queryableFields: const QueryableFields.all(),
    configChanges: const Stream.empty(),
  );

  void typeUntilSettled(
    void Function(AdvancedSearchController controller, FakeAsync time) typing,
  ) => fakeAsync((time) {
    final controller = createController();
    typing(controller, time);
    time.elapse(AdvancedSearchController.typingSettleDuration);
    unawaited(controller.dispose());
    time.flushMicrotasks();
  });
}
