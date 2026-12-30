import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:equatable/equatable.dart';

sealed class SelectMeetingState with Equatable {
  @override
  List<Object?> get props => [];

  const SelectMeetingState();
}

final class SelectMeetingLoading extends SelectMeetingState {
  const SelectMeetingLoading();
}

final class SelectMeetingLoadFailed extends SelectMeetingState {
  const SelectMeetingLoadFailed();
}

final class SelectMeetingLoaded extends SelectMeetingState {
  final List<Meeting> meetings;

  @override
  List<Object?> get props => [meetings];

  const SelectMeetingLoaded(this.meetings);
}
