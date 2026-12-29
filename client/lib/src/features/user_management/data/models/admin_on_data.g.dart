// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'admin_on_data.dart';

// **************************************************************************
// QueryableFieldsGenerator
// **************************************************************************

class AdminOnDataFields {
  factory AdminOnDataFields() => _instance;

  AdminOnDataFields._();

  static final AdminOnDataFields _instance = AdminOnDataFields._();

  final FieldMetadata<Area> area = FieldMetadata<Area>(
    getValue: (obj) => obj is AdminOnData ? obj.area : null,
    parentType: AdminOnData,
    name: 'area',
    label: t.userManagement.adminOnDataFields.area,
    isCodeOnly: false,
    operators: {
      ...MultiSelectOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> areaAllowExport = FieldMetadata<bool>(
    getValue: (obj) => obj is AdminOnData ? obj.areaAllowExport : null,
    parentType: AdminOnData,
    name: 'areaAllowExport',
    label: t.userManagement.adminOnDataFields.areaAllowExport,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> areaAllowEdit = FieldMetadata<bool>(
    getValue: (obj) => obj is AdminOnData ? obj.areaAllowEdit : null,
    parentType: AdminOnData,
    name: 'areaAllowEdit',
    label: t.userManagement.adminOnDataFields.areaAllowEdit,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> areaAdminOnUsers = FieldMetadata<bool>(
    getValue: (obj) => obj is AdminOnData ? obj.areaAdminOnUsers : null,
    parentType: AdminOnData,
    name: 'areaAdminOnUsers',
    label: t.userManagement.adminOnDataFields.areaAdminOnUsers,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<Service> service = FieldMetadata<Service>(
    getValue: (obj) => obj is AdminOnData ? obj.service : null,
    parentType: AdminOnData,
    name: 'service',
    label: t.userManagement.adminOnDataFields.service,
    isCodeOnly: false,
    operators: {
      ...MultiSelectOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<StudyYear> serviceStudyYearData =
      FieldMetadata<StudyYear>(
        getValue: (obj) => obj is AdminOnData ? obj.serviceStudyYearData : null,
        parentType: AdminOnData,
        name: 'serviceStudyYearData',
        label: t.userManagement.adminOnDataFields.serviceStudyYearData,
        isCodeOnly: false,
        operators: {
          ...MultiSelectOperator.values,
          PrimitiveOperator.isNull,
          PrimitiveOperator.isNotNull,
        },
      );

  final FieldMetadata<Gender> serviceGender = FieldMetadata<Gender>(
    getValue: (obj) => obj is AdminOnData ? obj.serviceGender : null,
    parentType: AdminOnData,
    name: 'serviceGender',
    label: t.userManagement.adminOnDataFields.serviceGender,
    isCodeOnly: false,
    operators: {...GenderOperator.values},
  );

  final FieldMetadata<bool> serviceAllowExport = FieldMetadata<bool>(
    getValue: (obj) => obj is AdminOnData ? obj.serviceAllowExport : null,
    parentType: AdminOnData,
    name: 'serviceAllowExport',
    label: t.userManagement.adminOnDataFields.serviceAllowExport,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> serviceAllowExportAttendance = FieldMetadata<bool>(
    getValue: (obj) =>
        obj is AdminOnData ? obj.serviceAllowExportAttendance : null,
    parentType: AdminOnData,
    name: 'serviceAllowExportAttendance',
    label: t.userManagement.adminOnDataFields.serviceAllowExportAttendance,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> serviceAllowEdit = FieldMetadata<bool>(
    getValue: (obj) => obj is AdminOnData ? obj.serviceAllowEdit : null,
    parentType: AdminOnData,
    name: 'serviceAllowEdit',
    label: t.userManagement.adminOnDataFields.serviceAllowEdit,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> serviceAllowRecordAttendance = FieldMetadata<bool>(
    getValue: (obj) =>
        obj is AdminOnData ? obj.serviceAllowRecordAttendance : null,
    parentType: AdminOnData,
    name: 'serviceAllowRecordAttendance',
    label: t.userManagement.adminOnDataFields.serviceAllowRecordAttendance,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool>
  serviceAllowRecordServantsAttendance = FieldMetadata<bool>(
    getValue: (obj) =>
        obj is AdminOnData ? obj.serviceAllowRecordServantsAttendance : null,
    parentType: AdminOnData,
    name: 'serviceAllowRecordServantsAttendance',
    label:
        t.userManagement.adminOnDataFields.serviceAllowRecordServantsAttendance,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> serviceAdminOnUsers = FieldMetadata<bool>(
    getValue: (obj) => obj is AdminOnData ? obj.serviceAdminOnUsers : null,
    parentType: AdminOnData,
    name: 'serviceAdminOnUsers',
    label: t.userManagement.adminOnDataFields.serviceAdminOnUsers,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> serviceWriteRelatedFamilies = FieldMetadata<bool>(
    getValue: (obj) =>
        obj is AdminOnData ? obj.serviceWriteRelatedFamilies : null,
    parentType: AdminOnData,
    name: 'serviceWriteRelatedFamilies',
    label: t.userManagement.adminOnDataFields.serviceWriteRelatedFamilies,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<Class> classes = FieldMetadata<Class>(
    getValue: (obj) => obj is AdminOnData ? obj.classes : null,
    parentType: AdminOnData,
    name: 'classes',
    label: t.userManagement.adminOnDataFields.classes,
    isCodeOnly: false,
    isOrderable: false,
    operators: {...MultiSelectOperator.values},
  );

  final FieldMetadata<Group> group = FieldMetadata<Group>(
    getValue: (obj) => obj is AdminOnData ? obj.group : null,
    parentType: AdminOnData,
    name: 'group',
    label: t.userManagement.adminOnDataFields.group,
    isCodeOnly: false,
    operators: {
      ...MultiSelectOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> groupAllowExport = FieldMetadata<bool>(
    getValue: (obj) => obj is AdminOnData ? obj.groupAllowExport : null,
    parentType: AdminOnData,
    name: 'groupAllowExport',
    label: t.userManagement.adminOnDataFields.groupAllowExport,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> groupAllowExportAttendance = FieldMetadata<bool>(
    getValue: (obj) =>
        obj is AdminOnData ? obj.groupAllowExportAttendance : null,
    parentType: AdminOnData,
    name: 'groupAllowExportAttendance',
    label: t.userManagement.adminOnDataFields.groupAllowExportAttendance,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> groupAllowEdit = FieldMetadata<bool>(
    getValue: (obj) => obj is AdminOnData ? obj.groupAllowEdit : null,
    parentType: AdminOnData,
    name: 'groupAllowEdit',
    label: t.userManagement.adminOnDataFields.groupAllowEdit,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> groupAllowRecordAttendance = FieldMetadata<bool>(
    getValue: (obj) =>
        obj is AdminOnData ? obj.groupAllowRecordAttendance : null,
    parentType: AdminOnData,
    name: 'groupAllowRecordAttendance',
    label: t.userManagement.adminOnDataFields.groupAllowRecordAttendance,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> groupAllowRecordServantsAttendance =
      FieldMetadata<bool>(
        getValue: (obj) =>
            obj is AdminOnData ? obj.groupAllowRecordServantsAttendance : null,
        parentType: AdminOnData,
        name: 'groupAllowRecordServantsAttendance',
        label: t
            .userManagement
            .adminOnDataFields
            .groupAllowRecordServantsAttendance,
        isCodeOnly: false,
        operators: {
          ...BooleanOperator.values,
          PrimitiveOperator.isNull,
          PrimitiveOperator.isNotNull,
        },
      );

  final FieldMetadata<bool> groupAdminOnUsers = FieldMetadata<bool>(
    getValue: (obj) => obj is AdminOnData ? obj.groupAdminOnUsers : null,
    parentType: AdminOnData,
    name: 'groupAdminOnUsers',
    label: t.userManagement.adminOnDataFields.groupAdminOnUsers,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<bool> groupWriteRelatedFamilies = FieldMetadata<bool>(
    getValue: (obj) =>
        obj is AdminOnData ? obj.groupWriteRelatedFamilies : null,
    parentType: AdminOnData,
    name: 'groupWriteRelatedFamilies',
    label: t.userManagement.adminOnDataFields.groupWriteRelatedFamilies,
    isCodeOnly: false,
    operators: {
      ...BooleanOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<User> user = FieldMetadata<User>(
    getValue: (obj) => obj is AdminOnData ? obj.user : null,
    parentType: AdminOnData,
    name: 'user',
    label: t.userManagement.adminOnDataFields.user,
    isCodeOnly: false,
    operators: {
      ...MultiSelectOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  late final List<FieldMetadata<Object>> allFields = [
    area,
    areaAllowExport,
    areaAllowEdit,
    areaAdminOnUsers,
    service,
    serviceStudyYearData,
    serviceGender,
    serviceAllowExport,
    serviceAllowExportAttendance,
    serviceAllowEdit,
    serviceAllowRecordAttendance,
    serviceAllowRecordServantsAttendance,
    serviceAdminOnUsers,
    serviceWriteRelatedFamilies,
    classes,
    group,
    groupAllowExport,
    groupAllowExportAttendance,
    groupAllowEdit,
    groupAllowRecordAttendance,
    groupAllowRecordServantsAttendance,
    groupAdminOnUsers,
    groupWriteRelatedFamilies,
    user,
  ];

  late final Map<String, FieldMetadata<Object>> allFieldsByName = {
    'area': area,
    'areaAllowExport': areaAllowExport,
    'areaAllowEdit': areaAllowEdit,
    'areaAdminOnUsers': areaAdminOnUsers,
    'service': service,
    'serviceStudyYearData': serviceStudyYearData,
    'serviceGender': serviceGender,
    'serviceAllowExport': serviceAllowExport,
    'serviceAllowExportAttendance': serviceAllowExportAttendance,
    'serviceAllowEdit': serviceAllowEdit,
    'serviceAllowRecordAttendance': serviceAllowRecordAttendance,
    'serviceAllowRecordServantsAttendance':
        serviceAllowRecordServantsAttendance,
    'serviceAdminOnUsers': serviceAdminOnUsers,
    'serviceWriteRelatedFamilies': serviceWriteRelatedFamilies,
    'classes': classes,
    'group': group,
    'groupAllowExport': groupAllowExport,
    'groupAllowExportAttendance': groupAllowExportAttendance,
    'groupAllowEdit': groupAllowEdit,
    'groupAllowRecordAttendance': groupAllowRecordAttendance,
    'groupAllowRecordServantsAttendance': groupAllowRecordServantsAttendance,
    'groupAdminOnUsers': groupAdminOnUsers,
    'groupWriteRelatedFamilies': groupWriteRelatedFamilies,
    'user': user,
  };
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOnData _$AdminOnDataFromJson(Map json) => AdminOnData(
  permissionId: json['permissionId'] as String,
  classes:
      (json['classes'] as List<dynamic>?)
          ?.map((e) => Class.fromJson(Map<String, Object?>.from(e as Map)))
          .toList() ??
      const [],
  serviceGender: json['serviceGender'] == null
      ? Gender.any
      : const GenderIsMaleConverter().fromJson(json['serviceGender'] as bool?),
  area: json['area'] == null
      ? null
      : Area.fromJson(Map<String, Object?>.from(json['area'] as Map)),
  areaAllowExport: json['areaAllowExport'] as bool?,
  areaAllowEdit: json['areaAllowEdit'] as bool?,
  areaAdminOnUsers: json['areaAdminOnUsers'] as bool?,
  service: json['service'] == null
      ? null
      : Service.fromJson(Map<String, Object?>.from(json['service'] as Map)),
  serviceStudyYearData: json['serviceStudyYearData'] == null
      ? null
      : StudyYear.fromJson(
          Map<String, Object?>.from(json['serviceStudyYearData'] as Map),
        ),
  serviceAllowExport: json['serviceAllowExport'] as bool?,
  serviceAllowExportAttendance: json['serviceAllowExportAttendance'] as bool?,
  serviceAllowEdit: json['serviceAllowEdit'] as bool?,
  serviceAllowRecordAttendance: json['serviceAllowRecordAttendance'] as bool?,
  serviceAllowRecordServantsAttendance:
      json['serviceAllowRecordServantsAttendance'] as bool?,
  serviceAdminOnUsers: json['serviceAdminOnUsers'] as bool?,
  serviceWriteRelatedFamilies: json['serviceWriteRelatedFamilies'] as bool?,
  group: json['group'] == null
      ? null
      : Group.fromJson(Map<String, Object?>.from(json['group'] as Map)),
  groupAllowExport: json['groupAllowExport'] as bool?,
  groupAllowExportAttendance: json['groupAllowExportAttendance'] as bool?,
  groupAllowEdit: json['groupAllowEdit'] as bool?,
  groupAllowRecordAttendance: json['groupAllowRecordAttendance'] as bool?,
  groupAllowRecordServantsAttendance:
      json['groupAllowRecordServantsAttendance'] as bool?,
  groupAdminOnUsers: json['groupAdminOnUsers'] as bool?,
  groupWriteRelatedFamilies: json['groupWriteRelatedFamilies'] as bool?,
  user: json['user'] == null
      ? null
      : User.fromJson(Map<String, Object?>.from(json['user'] as Map)),
);

Map<String, dynamic> _$AdminOnDataToJson(
  AdminOnData instance,
) => <String, dynamic>{
  'permissionId': instance.permissionId,
  'area': instance.area?.toJson(),
  'areaAllowExport': instance.areaAllowExport,
  'areaAllowEdit': instance.areaAllowEdit,
  'areaAdminOnUsers': instance.areaAdminOnUsers,
  'service': instance.service?.toJson(),
  'serviceStudyYearData': instance.serviceStudyYearData?.toJson(),
  'serviceGender': const GenderIsMaleConverter().toJson(instance.serviceGender),
  'serviceAllowExport': instance.serviceAllowExport,
  'serviceAllowExportAttendance': instance.serviceAllowExportAttendance,
  'serviceAllowEdit': instance.serviceAllowEdit,
  'serviceAllowRecordAttendance': instance.serviceAllowRecordAttendance,
  'serviceAllowRecordServantsAttendance':
      instance.serviceAllowRecordServantsAttendance,
  'serviceAdminOnUsers': instance.serviceAdminOnUsers,
  'serviceWriteRelatedFamilies': instance.serviceWriteRelatedFamilies,
  'classes': instance.classes.map((e) => e.toJson()).toList(),
  'group': instance.group?.toJson(),
  'groupAllowExport': instance.groupAllowExport,
  'groupAllowExportAttendance': instance.groupAllowExportAttendance,
  'groupAllowEdit': instance.groupAllowEdit,
  'groupAllowRecordAttendance': instance.groupAllowRecordAttendance,
  'groupAllowRecordServantsAttendance':
      instance.groupAllowRecordServantsAttendance,
  'groupAdminOnUsers': instance.groupAdminOnUsers,
  'groupWriteRelatedFamilies': instance.groupWriteRelatedFamilies,
  'user': instance.user?.toJson(),
};
