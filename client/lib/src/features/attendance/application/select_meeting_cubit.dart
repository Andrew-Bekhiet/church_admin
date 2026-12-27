import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SelectMeetingCubit extends Cubit<SelectMeetingState> {
  final PaginatableStreamBase<Meeting> _meetings;
  late final StreamSubscription<List<Meeting>> _meetingsSubscription;

  SelectMeetingCubit({MeetingsDAO? dao})
    : _meetings = (dao ?? DatabaseService.I.meetings).streamAllInListingOrder(),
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
      LoggingService.I.exception(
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
