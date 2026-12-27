import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_range_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_time_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/data_analysis/data/models/aggregate_data.dart';
import 'package:church_admin/src/features/data_checks/domain/models/has_data_check.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/fcm_token.dart';
import 'package:church_admin/src/features/user_management/data/models/invitation.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/relationships/users_permissions_rel.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/data/models/user_preferences.dart';
import 'package:church_admin/src/features/user_management/data/models/user_type.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'الخدام', keyField: 'uid', extensible: true)
class User extends ViewableWithIDAndImage
    with _$User
    implements SerializableExtra {
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'معرف المستخدم', codeOnly: true)
  final String uid;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;

  @QueryableField(label: 'البريد الإلكتروني', codeOnly: true)
  final String? email;

  @LocalDateTimeConverter()
  @QueryableField(label: 'أخر تحديث للصورة')
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  @QueryableField(label: 'مسؤول عن')
  final List<AdminOnData>? adminOn;

  @JsonKey(fromJson: permissionsSetFromJson, toJson: permissionsSetToJson)
  @QueryableField.manyToMany(through: UsersPermissionsRel, select: 'permission')
  final PermissionsSet permissions;

  final String? authId;

  @QueryableField(label: 'أخر تحديث البيانات')
  final LastRecordedByInfo? lastEdit;

  @QueryableField(label: 'بيانات المخدوم')
  final Person? person;

  final UserPreferences? preferences;

  @JsonKey(defaultValue: <FcmToken>[])
  final List<FcmToken> fcmTokens;

  final List<AdminOnData>? servicesHistory;

  final List<AdminOnData>? classesHistory;

  final List<AdminOnData>? groupsHistory;

  final Invitation? invitation;

  @JsonKey(includeToJson: false)
  @QueryableField(label: 'currentUserCanManageThisUser', codeOnly: true)
  final bool currentUserCanManageThisUser;

  @JsonKey(unknownEnumValue: UserType.unknownNonHuman)
  @QueryableField(label: 'نوع الحساب', codeOnly: true)
  final UserType userType;

  @override
  ObjectImageInfo get imageInfo =>
      FunctionsObjectImageInfo('users', id, lastUpdatedTime: photoUpdatedAt);

  @override
  String get typeName => AdvancedQueriesMetadata().user.name;

  @override
  String get id => uid;

  bool get canManageSomeUsers =>
      permissions.manageAllUsers ||
      permissions.onboardUsers ||
      (adminOn?.any(
            (p) =>
                (p.areaAdminOnUsers ?? false) ||
                (p.serviceAdminOnUsers ?? false) ||
                (p.groupAdminOnUsers ?? false),
          ) ??
          false);

  const User({
    required this.uid,
    required this.name,
    this.permissions = const PermissionsSet.empty(),
    this.fcmTokens = const [],
    this.currentUserCanManageThisUser = false,
    this.userType = UserType.human,
    this.email,
    this.photoUpdatedAt,
    this.blurhash,
    this.adminOn,
    this.authId,
    this.lastEdit,
    this.person,
    this.preferences,
    this.servicesHistory,
    this.classesHistory,
    this.groupsHistory,
    this.invitation,
  });

  factory User.fromJson(Map<String, Object?> json) => _$UserFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$UserToJson(this);

  bool canEditObject(ViewableWithID object) {
    if (object case User(:final userType) when userType.isAutomated) {
      return false;
    }
    if (permissions.writeAllData) return true;

    return switch (object) {
      Area(:final userCanEdit) ||
      Street(:final userCanEdit) ||
      Store(:final userCanEdit) ||
      Family(:final userCanEdit) ||
      Service(:final userCanEdit) ||
      Group(:final userCanEdit) ||
      Class(:final userCanEdit) ||
      Person(:final userCanEdit) => userCanEdit,
      User(:final currentUserCanManageThisUser, :final uid) =>
        currentUserCanManageThisUser && this.uid != uid,
      _ => false,
    };
  }

  bool canDeleteData() => permissions.deleteData;

  bool canManageFingerprintIdsOf(Person person) =>
      permissions.manageFingerprintIds && canEditObject(person);

  bool canChangeDataCheck(HasDataCheck object) =>
      permissions.changeDataChecks && object.userCanEdit;
}

// Extends the generated private base, which only this library can see
// ignore: solid_lints/avoid_multiple_declarations_per_file
class UserFields extends _UserFields {
  FieldMetadata<String> get authId => FieldMetadata<String>(
    parentType: User,
    name: 'authId',
    label: 'معرف حساب Firebase',
    operators: {...StringOperator.values},
    isCodeOnly: true,
    getValue: (obj) => obj is User ? obj.authId : null,
  );

  FieldMetadata<AggregateData> get permissionsAggregate => FieldMetadata(
    parentType: User,
    name: 'permissionsAggregate',
    label: 'permissionsAggregate',
    isCodeOnly: true,
    isOrderable: false,
    operators: {...MultiSelectOperator.values},
    getValue: (obj) => obj is User ? obj.permissions : null,
  );

  @override
  List<FieldMetadata<Object>> get allFields => [
    ...super.allFields,
    permissionsAggregate,
  ];

  @override
  Map<String, FieldMetadata<Object>> get allFieldsByName {
    return {
      ...super.allFieldsByName,
      permissionsAggregate.name: permissionsAggregate,
    };
  }

  UserFields();
}
