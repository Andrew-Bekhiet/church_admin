import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:json_annotation/json_annotation.dart';

part 'users_permissions_rel.g.dart';

@Queryable(label: 'صلاحيات المستخدم')
@JsonSerializable()
class UsersPermissionsRel {
  @QueryableField(label: 'uid')
  final String uid;
  @QueryableField(label: 'بيانات الخادم')
  final User user;
  @QueryableField(label: 'الصلاحية')
  final UserPermission permission;

  const UsersPermissionsRel({
    required this.uid,
    required this.user,
    required this.permission,
  });

  factory UsersPermissionsRel.fromJson(Map<String, dynamic> json) =>
      _$UsersPermissionsRelFromJson(json);
}
