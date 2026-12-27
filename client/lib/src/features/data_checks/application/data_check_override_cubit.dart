import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/analytics/domain/models/attempt_outcome.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/data_checks_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/data_checks/application/data_check_override_error.dart';
import 'package:church_admin/src/features/data_checks/application/data_check_override_state.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check_override.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DataCheckOverrideCubit extends Cubit<DataCheckOverrideState> {
  final DataChecksDAO _dao;
  final AnalyticsService _analyticsService;

  DataCheckOverrideCubit({
    required DataCheck dataCheck,
    DataChecksDAO? dao,
    AnalyticsService? analyticsService,
  }) : _dao = dao ?? DatabaseService.I.dataChecks,
       _analyticsService = analyticsService ?? AnalyticsService.I,
       super(DataCheckOverrideState(dataCheck: dataCheck));

  Future<void> choose(DataCheckOverride override) async {
    if (state.isSaving) return;

    final previous = state.dataCheck;
    if (previous.userOverride == override) return;

    emit(
      DataCheckOverrideState(
        dataCheck: previous.withUserOverride(override),
        isSaving: true,
      ),
    );

    final failure = await _save(previous.familyId, override);
    _analyticsService.track(
      DataCheckOverrideSelect(
        dataCheck: previous,
        selected: override,
        outcome: switch (failure) {
          null => const AttemptSucceeded(),
          final error => AttemptFailed(error.name),
        },
      ),
    );
    if (isClosed) return;

    emit(
      DataCheckOverrideState(
        dataCheck: failure == null ? state.dataCheck : previous,
        error: failure,
      ),
    );
  }

  Future<DataCheckOverrideError?> _save(
    String familyId,
    DataCheckOverride override,
  ) async {
    try {
      if (override.asBoolean case final isComplete?) {
        final applied = await _dao.tryOverride(
          familyId: familyId,
          isComplete: isComplete,
        );

        return applied ? null : DataCheckOverrideError.notPermitted;
      }

      final cleared = await _dao.tryClearOverride(familyId: familyId);

      return cleared ? null : DataCheckOverrideError.notPermitted;
    } catch (error, stackTrace) {
      unawaited(
        LoggingService.I.exception(
          LogRecord(
            moduleName: '$DataCheckOverrideCubit',
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      );

      return DataCheckOverrideError.saveFailed;
    }
  }
}
