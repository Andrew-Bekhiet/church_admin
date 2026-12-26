import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MeetingActionsCubit extends Cubit<MeetingAction?> {
  final MeetingsDAO _meetings;
  final ServicesDAO _services;
  final GroupsDAO _groups;
  final AnalyticsService _analyticsService;

  bool _isRunning = false;

  MeetingActionsCubit({
    MeetingsDAO? meetings,
    ServicesDAO? services,
    GroupsDAO? groups,
    AnalyticsService? analyticsService,
  }) : _meetings = meetings ?? DatabaseService.I.meetings,
       _services = services ?? DatabaseService.I.services,
       _groups = groups ?? DatabaseService.I.groups,
       _analyticsService = analyticsService ?? AnalyticsService.I,
       super(null);

  Future<bool> tryArchive(Meeting meeting) => _tryRun(
    MeetingAction.archive,
    meeting,
    () => _changeArchived(meeting, isArchived: true),
  );

  Future<bool> tryRestore(Meeting archived, {bool asDefault = false}) =>
      _tryRun(MeetingAction.restore, archived, () async {
        await _changeArchived(archived, isArchived: false);
        if (asDefault) await _makeDefaultOfOwner(archived, archived.id);
      });

  Future<bool> trySetDefault(Meeting meeting) => _tryRun(
    MeetingAction.setDefault,
    meeting,
    () => _makeDefaultOfOwner(meeting, meeting.id),
  );

  Future<bool> tryReturnDefaultTo(String previousDefaultId, Meeting meeting) =>
      _tryRun(
        MeetingAction.setDefault,
        meeting,
        () => _makeDefaultOfOwner(meeting, previousDefaultId),
      );

  Future<bool> _tryRun(
    MeetingAction action,
    Meeting meeting,
    Future<void> Function() change,
  ) async {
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
        MeetingActionTaken(meeting, action: action, isSuccess: isSuccess),
      );
      if (!isClosed) emit(null);
    }
  }

  Future<void> _changeArchived(
    Meeting meeting, {
    required bool isArchived,
  }) async {
    final saved = await _meetings.updateObject(
      oldObject: meeting.copyWith(isArchived: !isArchived),
      newObject: meeting.copyWith(isArchived: isArchived),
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
