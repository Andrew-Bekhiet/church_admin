import 'package:church_admin/church_admin.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_on_data.freezed.dart';
part 'admin_on_data.g.dart';

@freezed
@Queryable(label: 'صلاحيات الإدارة على البيانات')
@JsonSerializable()
class AdminOnData with _$AdminOnData implements ToJson {
  final String permissionId;

  @QueryableField(label: 'المنطقة')
  final Area? area;

  @QueryableField(label: 'يمكنه تصدير بيانات المنطقة')
  final bool? areaAllowExport;

  @QueryableField(label: 'يمكنه تعديل المنطقة')
  final bool? areaAllowEdit;

  @QueryableField(label: 'مسؤول عن خدام المنطقة')
  final bool? areaAdminOnUsers;

  @QueryableField(label: 'الخدمة')
  final Service? service;

  @QueryableField(label: 'السنة الدراسية')
  final StudyYear? serviceStudyYearData;

  @GenderIsMaleConverter()
  @QueryableField(label: 'نوع المخدومين المسؤول عنهم')
  final Gender serviceGender;

  @QueryableField(label: 'يمكنه تصدير بيانات الخدمة')
  final bool? serviceAllowExport;

  @QueryableField(label: 'يمكنه تصدير حضور الخدمة')
  final bool? serviceAllowExportAttendance;

  @QueryableField(label: 'يمكنه تعديل الخدمة')
  final bool? serviceAllowEdit;

  @QueryableField(label: 'يمكنه تسجيل الحضور للمخدومين بالخدمة')
  final bool? serviceAllowRecordAttendance;

  @QueryableField(label: 'يمكنه تسجيل الحضور للخدام بالخدمة')
  final bool? serviceAllowRecordServantsAttendance;

  @QueryableField(label: 'مسؤول عن خدام الخدمة')
  final bool? serviceAdminOnUsers;

  @QueryableField(label: 'يمكنه رؤية وتعديل عائلات المخدومين بالخدمة')
  final bool? serviceWriteRelatedFamilies;

  @QueryableField(label: 'الفصول')
  final List<Class> classes;

  @QueryableField(label: 'المجموعة')
  final Group? group;

  @QueryableField(label: 'يمكنه تصدير بيانات المجموعة')
  final bool? groupAllowExport;

  @QueryableField(label: 'يمكنه تصدير حضور المجموعة')
  final bool? groupAllowExportAttendance;

  @QueryableField(label: 'يمكنه تعديل المجموعة')
  final bool? groupAllowEdit;

  @QueryableField(label: 'يمكنه تسجيل الحضور للمخدومين بالمجموعة')
  final bool? groupAllowRecordAttendance;

  @QueryableField(label: 'يمكنه تسجيل الحضور للخدام بالمجموعة')
  final bool? groupAllowRecordServantsAttendance;

  @QueryableField(label: 'مسؤول عن خدام المجموعة')
  final bool? groupAdminOnUsers;

  @QueryableField(label: 'يمكنه رؤية وتعديل عائلات المخدومين بالمجموعة')
  final bool? groupWriteRelatedFamilies;

  @QueryableField(label: 'بيانات الخادم')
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

  String describeServicePermission() =>
      switch ((serviceStudyYearData, serviceGender)) {
        (null, Gender.any) => '(جميع البيانات داخل الخدمة)',
        (null, Gender.male) => '(جميع البنين في الخدمة)',
        (null, Gender.female) => '(جميع البنات داخل الخدمة)',
        (final studyYear?, Gender.any) => '(جميع بيانات ${studyYear.name})',
        (final studyYear?, final gender) =>
          '(${studyYear.name} ${gender.groupLabel})',
      };
}
