import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/gender_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender_is_male_converter.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/to_json.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_admin_scope.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_on_data.freezed.dart';
part 'admin_on_data.g.dart';

@freezed
@Queryable()
@JsonSerializable()
class AdminOnData with _$AdminOnData implements ToJson {
  final String permissionId;

  @QueryableField()
  final Area? area;

  @QueryableField()
  final bool? areaAllowExport;

  @QueryableField()
  final bool? areaAllowEdit;

  @QueryableField()
  final bool? areaAdminOnUsers;

  @QueryableField()
  final Service? service;

  @QueryableField()
  final StudyYear? serviceStudyYearData;

  @GenderIsMaleConverter()
  @QueryableField()
  final Gender serviceGender;

  @QueryableField()
  final bool? serviceAllowExport;

  @QueryableField()
  final bool? serviceAllowExportAttendance;

  @QueryableField()
  final bool? serviceAllowEdit;

  @QueryableField()
  final bool? serviceAllowRecordAttendance;

  @QueryableField()
  final bool? serviceAllowRecordServantsAttendance;

  @QueryableField()
  final bool? serviceAdminOnUsers;

  @QueryableField()
  final bool? serviceWriteRelatedFamilies;

  @QueryableField()
  final List<Class> classes;

  @QueryableField()
  final Group? group;

  @QueryableField()
  final bool? groupAllowExport;

  @QueryableField()
  final bool? groupAllowExportAttendance;

  @QueryableField()
  final bool? groupAllowEdit;

  @QueryableField()
  final bool? groupAllowRecordAttendance;

  @QueryableField()
  final bool? groupAllowRecordServantsAttendance;

  @QueryableField()
  final bool? groupAdminOnUsers;

  @QueryableField()
  final bool? groupWriteRelatedFamilies;

  @QueryableField()
  final User? user;

  bool get allowsManagingUsers =>
      (serviceAdminOnUsers ?? false) ||
      (groupAdminOnUsers ?? false) ||
      (areaAdminOnUsers ?? false);

  bool get allowsWritingRelatedFamilies =>
      (serviceWriteRelatedFamilies ?? false) ||
      (groupWriteRelatedFamilies ?? false);

  bool get allowsEditing =>
      (serviceAllowEdit ?? false) ||
      (groupAllowEdit ?? false) ||
      (areaAllowEdit ?? false);

  bool get allowsExporting =>
      (serviceAllowExport ?? false) ||
      (groupAllowExport ?? false) ||
      (areaAllowExport ?? false);

  bool get allowsExportingAttendance =>
      (serviceAllowExportAttendance ?? false) ||
      (groupAllowExportAttendance ?? false);

  bool get allowsRecordingAttendance =>
      (serviceAllowRecordAttendance ?? false) ||
      (groupAllowRecordAttendance ?? false);

  bool get allowsRecordingServantsAttendance =>
      (serviceAllowRecordServantsAttendance ?? false) ||
      (groupAllowRecordServantsAttendance ?? false);

  const AdminOnData({
    required this.permissionId,
    this.classes = const [],
    this.serviceGender = Gender.any,
    this.area,
    this.areaAllowExport,
    this.areaAllowEdit,
    this.areaAdminOnUsers,
    this.service,
    this.serviceStudyYearData,
    this.serviceAllowExport,
    this.serviceAllowExportAttendance,
    this.serviceAllowEdit,
    this.serviceAllowRecordAttendance,
    this.serviceAllowRecordServantsAttendance,
    this.serviceAdminOnUsers,
    this.serviceWriteRelatedFamilies,
    this.group,
    this.groupAllowExport,
    this.groupAllowExportAttendance,
    this.groupAllowEdit,
    this.groupAllowRecordAttendance,
    this.groupAllowRecordServantsAttendance,
    this.groupAdminOnUsers,
    this.groupWriteRelatedFamilies,
    this.user,
  });

  factory AdminOnData.fromJson(Map<String, Object?> json) =>
      _$AdminOnDataFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$AdminOnDataToJson(this);

  bool canGiveAttendanceExportOn(UserAdminScope scope) =>
      allowsManagingUsers &&
      allowsExportingAttendance &&
      switch (scope.object) {
        Service(:final id) =>
          service?.id == id &&
              (serviceStudyYearData == null ||
                  serviceStudyYearData?.order == scope.studyYear?.order) &&
              (serviceGender == Gender.any || serviceGender == scope.gender),
        Group(:final id) => group?.id == id,
        _ => false,
      };
}
