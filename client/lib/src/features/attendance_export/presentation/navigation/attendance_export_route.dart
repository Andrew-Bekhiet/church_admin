part of 'package:church_admin/src/core/services/router/app_route.dart';

class AttendanceExportRoute extends HomeChildRoute {
  static const String routePath = '/attendance_export';

  final Meeting meeting;
  final AttendanceExportOptions initialOptions;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {'meeting_id': meeting.id};

  @override
  List<Object?> get props => [meeting, initialOptions];

  const AttendanceExportRoute({
    required this.meeting,
    required this.initialOptions,
  });

  @override
  Widget build(BuildContext context) {
    return AttendanceExportScreen(
      meeting: meeting,
      initialOptions: initialOptions,
    );
  }
}
