import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:equatable/equatable.dart';

sealed class ViewMeetingState extends Equatable {
  @override
  List<Object?> get props => const [];

  const ViewMeetingState();
}

final class ViewMeetingLoading extends ViewMeetingState {
  const ViewMeetingLoading();
}

final class ViewMeetingShown extends ViewMeetingState {
  final Meeting meeting;

  @override
  List<Object?> get props => [meeting];

  const ViewMeetingShown(this.meeting);
}

final class ViewMeetingNotFound extends ViewMeetingState {
  const ViewMeetingNotFound();
}

final class ViewMeetingLoadFailed extends ViewMeetingState {
  const ViewMeetingLoadFailed();
}
