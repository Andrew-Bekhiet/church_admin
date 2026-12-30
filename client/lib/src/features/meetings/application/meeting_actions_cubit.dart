import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/groups_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_action.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MeetingActionsCubit extends Cubit<MeetingAction?> {
  final MeetingsDAO _meetings;
  final ServicesDAO _services;
  final GroupsDAO _groups;
  final AnalyticsService _analyticsService;

  bool _isRunning = false;

  MeetingActionsCubit({
    required this._meetings,
    required this._services,
    required this._groups,
    required this._analyticsService,
  }) : super(null);

  Future<bool> tryArchive(Meeting meeting, {bool isUndo = false}) =>
      _tryRunAndTrackUnlessBusy(
        MeetingAction.archive,
        meeting,
        () => _changeArchived(meeting, isArchived: true),
        isUndo: isUndo,
      );

  Future<bool> tryRestore(
    Meeting archived, {
    bool asDefault = false,
    bool isUndo = false,
  }) => _tryRunAndTrackUnlessBusy(MeetingAction.restore, archived, () async {
    await _changeArchived(archived, isArchived: false);
    if (asDefault) await _makeDefaultOfOwner(archived, archived.id);
  }, isUndo: isUndo);

  Future<bool> trySetDefault(Meeting meeting) => _tryRunAndTrackUnlessBusy(
    MeetingAction.setDefault,
    meeting,
    () => _makeDefaultOfOwner(meeting, meeting.id),
    isUndo: false,
  );

  Future<bool> tryReturnDefaultTo(String previousDefaultId, Meeting meeting) =>
      _tryRunAndTrackUnlessBusy(
        MeetingAction.returnDefault,
        meeting,
        () => _makeDefaultOfOwner(meeting, previousDefaultId),
        isUndo: true,
      );

  Future<bool> _tryRunAndTrackUnlessBusy(
    MeetingAction action,
    Meeting meeting,
    Future<void> Function() change, {
    required bool isUndo,
  }) async {
    if (_isRunning) return false;

    _isRunning = true;
    bool isSuccess = false;
    if (!isClosed) emit(action);
    try {
      await change();
      isSuccess = true;

      return true;
    } finally {
      _isRunning = false;
      _analyticsService.track(
        MeetingActionAttempt(
          meeting,
          action: action,
          isUndo: isUndo,
          isSuccess: isSuccess,
        ),
      );
      if (!isClosed) emit(null);
    }
  }

  Future<void> _changeArchived(
    Meeting meeting, {
    required bool isArchived,
  }) async {
    final saved = await _meetings.changeArchived(
      meetingId: meeting.id,
      isArchived: isArchived,
    );
    if (saved == null) throw ObjectUpdateNotSavedException(meeting.id);
  }

  Future<void> _makeDefaultOfOwner(Meeting meeting, String defaultMeetingId) =>
      switch (meeting) {
        Meeting(:final service?) => _services.changeDefaultMeeting(
          serviceId: service.id,
          defaultMeetingId: defaultMeetingId,
        ),
        Meeting(:final group?) => _groups.changeDefaultMeeting(
          groupId: group.id,
          defaultMeetingId: defaultMeetingId,
        ),
        _ => throw StateError('Meeting ${meeting.id} has no service or group'),
      };
}
