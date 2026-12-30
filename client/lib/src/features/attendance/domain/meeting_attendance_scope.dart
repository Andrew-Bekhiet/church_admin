import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';

sealed class MeetingAttendanceScope {
  static MeetingAttendanceScope? fromAdminOnData(AdminOnData adminOnData) {
    switch (adminOnData) {
      case AdminOnData(
        :final service?,
        :final serviceGender,
        :final serviceStudyYearData,
        :final serviceAllowRecordAttendance,
        :final serviceAllowRecordServantsAttendance,
      ):
        return ServiceAttendanceScope(
          service: service,
          studyYear: serviceStudyYearData,
          gender: serviceGender,
          canRecordPersons: serviceAllowRecordAttendance ?? false,
          canRecordServants: serviceAllowRecordServantsAttendance ?? false,
        );

      case AdminOnData(
        :final group?,
        :final groupAllowRecordAttendance,
        :final groupAllowRecordServantsAttendance,
      ):
        return GroupAttendanceScope(
          group: group,
          canRecordPersons: groupAllowRecordAttendance ?? false,
          canRecordServants: groupAllowRecordServantsAttendance ?? false,
        );

      default:
        return null;
    }
  }

  final bool canRecordPersons;
  final bool canRecordServants;

  const MeetingAttendanceScope({
    required this.canRecordPersons,
    required this.canRecordServants,
  });

  bool coversMeeting(Meeting meeting);

  /// Whether it reaches persons of this study year and gender, in a meeting it
  /// covers.
  bool includesPersonsOf({
    required int? studyYearOrder,
    required Gender gender,
  });

  bool coversEveryoneIn(Meeting meeting);
}

final class ServiceAttendanceScope extends MeetingAttendanceScope {
  final Service service;
  final StudyYear? studyYear;

  final Gender gender;

  const ServiceAttendanceScope({
    required this.service,
    required super.canRecordPersons,
    required super.canRecordServants,
    this.gender = Gender.any,
    this.studyYear,
  });

  @override
  bool coversMeeting(Meeting meeting) {
    if (service.id != meeting.serviceId) return false;

    final studyYear = this.studyYear;

    final studyYearsMatch =
        studyYear == null ||
        meeting.serviceStudyYear == null ||
        studyYear.order == meeting.serviceStudyYear;

    return studyYearsMatch && gender.overlaps(meeting.serviceGender);
  }

  @override
  bool includesPersonsOf({
    required int? studyYearOrder,
    required Gender gender,
  }) =>
      (studyYear == null || studyYear?.order == studyYearOrder) &&
      (this.gender == Gender.any || this.gender == gender);

  @override
  bool coversEveryoneIn(Meeting meeting) =>
      service.id == meeting.serviceId &&
      (studyYear == null || studyYear?.order == meeting.serviceStudyYear) &&
      (gender == Gender.any || gender == meeting.serviceGender);
}

final class GroupAttendanceScope extends MeetingAttendanceScope {
  final Group group;

  const GroupAttendanceScope({
    required this.group,
    required super.canRecordPersons,
    required super.canRecordServants,
  });

  @override
  bool coversMeeting(Meeting meeting) => group.id == meeting.groupId;

  @override
  bool includesPersonsOf({
    required int? studyYearOrder,
    required Gender gender,
  }) => true;

  @override
  bool coversEveryoneIn(Meeting meeting) => coversMeeting(meeting);
}
