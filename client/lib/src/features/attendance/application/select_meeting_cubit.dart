import 'dart:async';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/features/attendance/application/select_meeting_state.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SelectMeetingCubit extends Cubit<SelectMeetingState> {
  final PaginatableStreamBase<Meeting> _meetings;
  final LoggingService _loggingService;
  late final StreamSubscription<List<Meeting>> _meetingsSubscription;

  SelectMeetingCubit({
    required MeetingsDAO meetingsDao,
    required this._loggingService,
  }) : _meetings = meetingsDao.streamAllInListingOrder(),
       super(const SelectMeetingLoading()) {
    _meetingsSubscription = _meetings.listen(
      _showUnarchivedMeetings,
      onError: _reportAndShowLoadError,
    );
  }

  void _showUnarchivedMeetings(List<Meeting> meetings) => emit(
    SelectMeetingLoaded([
      for (final meeting in meetings)
        if (!meeting.isArchived) meeting,
    ]),
  );

  void _reportAndShowLoadError(Object error, StackTrace stackTrace) {
    unawaited(
      _loggingService.exception(
        LogRecord(
          moduleName: '$SelectMeetingCubit',
          error: error,
          stackTrace: stackTrace,
        ),
      ),
    );
    emit(const SelectMeetingLoadFailed());
  }

  @override
  Future<void> close() async {
    await _meetingsSubscription.cancel();
    await _meetings.dispose();
    await super.close();
  }
}
