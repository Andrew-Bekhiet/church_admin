part of 'package:church_admin/src/core/services/router/app_route.dart';

class ViewMeetingRoute extends HomeChildRoute {
  static const String routePath = '/view_meeting';

  final String id;
  final Meeting? meeting;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {'meeting_id': id};

  @override
  List<Object?> get props => [id, meeting];

  const ViewMeetingRoute({required this.id, this.meeting});

  @override
  Widget build(BuildContext context) {
    return ViewMeetingScreen(meetingId: id, meeting: meeting);
  }
}
