import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/features/bulk_actions/application/bulk_action_invocation_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BulkActionInvocationCubit extends Cubit<BulkActionInvocationState> {
  final AnalyticsService _analytics;
  final LoggingService _logging;

  BulkActionInvocationCubit({
    AnalyticsService? analyticsService,
    LoggingService? loggingService,
  }) : _analytics = analyticsService ?? AnalyticsService.I,
       _logging = loggingService ?? LoggingService.I,
       super(const BulkActionIdle());

  Future<void> invoke({
    required String actionKey,
    required Set<Object?> items,
    required Future<void> Function() run,
  }) async {
    if (state is BulkActionRunning) return;

    _analytics.track(BulkActionInvoke(actionKey, items));
    emit(BulkActionRunning(actionKey));

    try {
      await Future.sync(run);
    } on Object catch (error, stackTrace) {
      _reportFailure(actionKey, error, stackTrace);
    } finally {
      if (!isClosed) emit(const BulkActionIdle());
    }
  }

  void _reportFailure(
    String actionKey,
    Object error,
    StackTrace stackTrace,
  ) => _logging
      .error(
        LogRecord(
          message: 'Bulk action $actionKey failed',
          moduleName: '$BulkActionInvocationCubit',
          error: error,
          stackTrace: stackTrace,
        ),
      )
      .ignore();
}
