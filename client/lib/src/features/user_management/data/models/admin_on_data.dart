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
    this.serviceAllowEdit,
    this.serviceAllowRecordAttendance,
    this.serviceAllowRecordServantsAttendance,
    this.serviceAdminOnUsers,
    this.serviceWriteRelatedFamilies,
    this.group,
    this.groupAllowExport,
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

  String describeServicePermission() =>
      switch ((serviceStudyYearData, serviceGender)) {
        (null, Gender.any) => '(جميع البيانات داخل الخدمة)',
        (null, Gender.male) => '(جميع البنين في الخدمة)',
        (null, Gender.female) => '(جميع البنات داخل الخدمة)',
        (final studyYear?, Gender.any) =>
          t.userManagement.servicePermission.oneStudyYear.any(
            studyYear: studyYear.name,
          ),
        (final studyYear?, final gender) =>
          '(${studyYear.name} ${gender.groupLabel})',
      };
}
