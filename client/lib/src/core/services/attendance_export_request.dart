import 'package:church_admin/src/core/graphql/scalars/date.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

@immutable
class AttendanceExportRequest with Equatable {
  final String meetingId;
  final String audience;
  final DateTime firstDay;
  final DateTime lastDay;
  final Set<int> studyYears;
  final bool? isMale;

  @override
  List<Object?> get props => [
    meetingId,
    audience,
    firstDay,
    lastDay,
    studyYears,
    isMale,
  ];

  const AttendanceExportRequest({
    required this.meetingId,
    required this.audience,
    required this.firstDay,
    required this.lastDay,
    required this.studyYears,
    required this.isMale,
  });

  Map<String, dynamic> toJson() => {
    'meetingId': meetingId,
    'audience': audience,
    'dayFrom': dateToString(firstDay),
    'dayTo': dateToString(lastDay),
    'studyYears': studyYears.toList(),
    'isMale': isMale,
  };
}
