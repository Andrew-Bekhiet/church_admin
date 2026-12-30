import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/features/meetings/application/view_meeting_state.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ViewMeetingCubit extends Cubit<ViewMeetingState> {
  final String _meetingId;
  final MeetingsDAO _meetings;
  final LoggingService _loggingService;

  StreamSubscription<Meeting?>? _subscription;

  ViewMeetingCubit({
    required this._meetingId,
    required this._meetings,
    required this._loggingService,
    Meeting? meeting,
  }) : super(switch (meeting) {
         final meeting? => ViewMeetingShown(meeting),
         null => const ViewMeetingLoading(),
       }) {
    _followServer();
  }

  void retryFailedLoad() {
    if (state is! ViewMeetingLoadFailed) return;

    emit(const ViewMeetingLoading());
    _followServer();
  }

  void _followServer() {
    unawaited(_subscription?.cancel());
    _subscription = _meetings
        .streamSingleById(id: _meetingId)
        .listen(
          (meeting) => emit(switch (meeting) {
            final meeting? => ViewMeetingShown(meeting),
            null => const ViewMeetingNotFound(),
          }),
          onError: _reportLoadErrorAndShowItUnlessMeetingIsShown,
        );
  }

  void _reportLoadErrorAndShowItUnlessMeetingIsShown(
    Object error,
    StackTrace stackTrace,
  ) {
    unawaited(
      _loggingService.exception(
        LogRecord(
          moduleName: '$ViewMeetingCubit',
          eventName: 'streamSingleById',
          error: error,
          stackTrace: stackTrace,
        ),
      ),
    );
    if (state is! ViewMeetingShown) emit(const ViewMeetingLoadFailed());
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();

    return super.close();
  }
}
