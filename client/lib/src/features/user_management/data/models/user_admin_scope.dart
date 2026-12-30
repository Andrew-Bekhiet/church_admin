import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';

class UserAdminScope<T extends ViewableWithID> {
  static const _undefined = Object();

  static UserAdminScope fromAdminOnData(AdminOnData adminOnData) {
    switch (adminOnData) {
      case AdminOnData(area: final area?):
        return UserAdminScope<Area>(
          object: area,
          canManageUsers: adminOnData.areaAdminOnUsers ?? false,
          canWriteData: adminOnData.areaAllowEdit ?? false,
          canExportData: adminOnData.areaAllowExport ?? false,
        );

      case AdminOnData(service: final service?):
        return UserAdminScope<Service>(
          object: service,
          canManageUsers: adminOnData.serviceAdminOnUsers ?? false,
          canWriteData: adminOnData.serviceAllowEdit ?? false,
          canExportData: adminOnData.serviceAllowExport ?? false,
          canExportAttendance:
              adminOnData.serviceAllowExportAttendance ?? false,
          canWriteRelatedFamilies:
              adminOnData.serviceWriteRelatedFamilies ?? false,
          canRecordAttendance:
              adminOnData.serviceAllowRecordAttendance ?? false,
          canRecordServantsAttendance:
              adminOnData.serviceAllowRecordServantsAttendance ?? false,
          studyYear: adminOnData.serviceStudyYearData,
          gender: adminOnData.serviceGender,
        );

      case AdminOnData(group: final group?):
        return UserAdminScope<Group>(
          object: group,
          canManageUsers: adminOnData.groupAdminOnUsers ?? false,
          canWriteData: adminOnData.groupAllowEdit ?? false,
          canExportData: adminOnData.groupAllowExport ?? false,
          canExportAttendance: adminOnData.groupAllowExportAttendance ?? false,
          canWriteRelatedFamilies:
              adminOnData.groupWriteRelatedFamilies ?? false,
          canRecordAttendance: adminOnData.groupAllowRecordAttendance ?? false,
          canRecordServantsAttendance:
              adminOnData.groupAllowRecordServantsAttendance ?? false,
        );

      default:
        throw Exception('AdminOnData has no scope object');
    }
  }

  final T object;
  final bool canManageUsers;
  final bool canWriteData;
  final bool canExportData;
  final bool? canWriteRelatedFamilies;
  final bool? canExportAttendance;
  final bool? canRecordAttendance;
  final bool? canRecordServantsAttendance;

  final StudyYear? studyYear;
  final Gender gender;

  UserAdminScope({
    required this.object,
    required this.canManageUsers,
    required this.canWriteData,
    required this.canExportData,
    this.gender = Gender.any,
    this.canWriteRelatedFamilies,
    this.canExportAttendance,
    this.canRecordAttendance,
    this.canRecordServantsAttendance,
    this.studyYear,
  });

  UserAdminScope copyWith({
    Object? studyYear = _undefined,
    Gender? gender,
    bool? canManageUsers,
    bool? canWriteData,
    bool? canExportData,
    bool? canWriteRelatedFamilies,
    bool? canExportAttendance,
    bool? canRecordAttendance,
    bool? canRecordServantsAttendance,
  }) {
    final newCanWriteData = canWriteData ?? this.canWriteData;

    return UserAdminScope(
      object: object,
      canManageUsers:
          newCanWriteData && (canManageUsers ?? this.canManageUsers),
      canWriteData: newCanWriteData,
      canExportData: canExportData ?? this.canExportData,
      canWriteRelatedFamilies:
          canWriteRelatedFamilies ?? this.canWriteRelatedFamilies,
      canExportAttendance: canExportAttendance ?? this.canExportAttendance,
      canRecordAttendance: canRecordAttendance ?? this.canRecordAttendance,
      canRecordServantsAttendance:
          canRecordServantsAttendance ?? this.canRecordServantsAttendance,
      studyYear: studyYear is StudyYear? ? studyYear : this.studyYear,
      gender: gender ?? this.gender,
    );
  }

  AdminOnData toAdminOnData({required String permissionId}) {
    switch (object) {
      case final Area area:
        return AdminOnData(
          permissionId: permissionId,
          area: area,
          areaAdminOnUsers: canManageUsers,
          areaAllowEdit: canWriteData,
          areaAllowExport: canExportData,
        );

      case final Service service:
        return AdminOnData(
          permissionId: permissionId,
          service: service,
          serviceAdminOnUsers: canManageUsers,
          serviceAllowEdit: canWriteData,
          serviceAllowExport: canExportData,
          serviceAllowExportAttendance: canExportAttendance,
          serviceWriteRelatedFamilies: canWriteRelatedFamilies,
          serviceAllowRecordAttendance: canRecordAttendance,
          serviceAllowRecordServantsAttendance: canRecordServantsAttendance,
          serviceStudyYearData: studyYear,
          serviceGender: gender,
        );

      case final Group group:
        return AdminOnData(
          permissionId: permissionId,
          group: group,
          groupAdminOnUsers: canManageUsers,
          groupAllowEdit: canWriteData,
          groupAllowExport: canExportData,
          groupAllowExportAttendance: canExportAttendance,
          groupWriteRelatedFamilies: canWriteRelatedFamilies,
          groupAllowRecordAttendance: canRecordAttendance,
          groupAllowRecordServantsAttendance: canRecordServantsAttendance,
        );

      default:
        throw Exception('Unexpected object type: ${object.runtimeType}');
    }
  }
}
