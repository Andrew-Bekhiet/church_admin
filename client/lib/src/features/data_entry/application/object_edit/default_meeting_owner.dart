import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';

abstract interface class DefaultMeetingOwner<T> {
  Meeting? draftDefaultMeetingOf(T created);

  T withIdAndDefaultMeeting(
    T edited, {
    required String id,
    required Meeting? defaultMeeting,
  });
}
