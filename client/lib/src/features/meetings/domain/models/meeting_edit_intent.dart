import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:equatable/equatable.dart';

sealed class MeetingEditIntent extends Equatable {
  const MeetingEditIntent();
}

sealed class CreateMeeting extends MeetingEditIntent {
  Meeting get blankMeeting;

  const CreateMeeting();
}

final class CreateMeetingInService extends CreateMeeting {
  final Service service;

  @override
  Meeting get blankMeeting => Meeting(
    id: '',
    name: '',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    color: service.color,
    service: service,
    serviceId: service.id,
  );

  @override
  List<Object?> get props => [service];

  const CreateMeetingInService({required this.service});
}

final class CreateMeetingInGroup extends CreateMeeting {
  final Group group;

  @override
  Meeting get blankMeeting => Meeting(
    id: '',
    name: '',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    color: group.color,
    group: group,
    groupId: group.id,
  );

  @override
  List<Object?> get props => [group];

  const CreateMeetingInGroup({required this.group});
}

final class UpdateMeeting extends MeetingEditIntent {
  final Meeting meeting;

  @override
  List<Object?> get props => [meeting];

  const UpdateMeeting({required this.meeting});
}
