import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission_section.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PermissionsSet extends DelegatingSet<UserPermission> with Equatable {
  Set<UserPermission> get permissions => this;

  bool get approved => contains(UserPermission.approved);

  bool get manageAllUsers => contains(UserPermission.manageAllUsers);
  bool get onboardUsers => contains(UserPermission.onboardUsers);
  bool get readAllData => contains(UserPermission.readAllData);
  bool get writeAllData => contains(UserPermission.writeAllData);

  bool get canRecordAllPersons =>
      readAllData && contains(UserPermission.recordAllAttendance);
  bool get canRecordAllServants =>
      readAllData && contains(UserPermission.recordAllServantsAttendance);
  bool get deleteData => contains(UserPermission.deleteData);
  bool get recoverDeleted => contains(UserPermission.recoverDeleted);
  bool get exportAllData => contains(UserPermission.exportAllData);
  bool get exportAllAttendance => contains(UserPermission.exportAllAttendance);
  bool get changeDataChecks => contains(UserPermission.changeDataChecks);
  bool get manageFingerprintIds =>
      contains(UserPermission.manageFingerprintIds);

  bool get isSuperAdmin => readAllData || writeAllData || manageAllUsers;

  Map<UserPermissionSection, List<UserPermission>> get groupedBySection {
    final heldBySection = UserPermission.values
        .where(
          (permission) =>
              permission != UserPermission.approved && contains(permission),
        )
        .groupListsBy((permission) => permission.section);

    return {
      for (final section in UserPermissionSection.values)
        if (heldBySection[section] case final held?) section: held,
    };
  }

  @override
  List<Object?> get props => toList();

  const PermissionsSet.empty() : super(const {});

  PermissionsSet.parse(Set<String> permissions)
    : super(
        permissions
            .map(UserPermission.tryParseMigratingLegacyName)
            .nonNulls
            .toSet(),
      );

  const PermissionsSet.fromSet(super.permissions);

  String toHumanReadableString() {
    if (!approved) {
      return t.userManagement.viewUser.notApproved;
    } else if (length == 1) {
      // Only approved
      return t.userManagement.permissionsSet.empty;
    }

    return where((e) => e != UserPermission.approved)
        .sorted((p1, p2) => p1.index.compareTo(p2.index))
        .map((e) => e.label)
        .join(t.userManagement.permissionsSet.separator);
  }

  Set<IconData> toIcons() {
    if (!approved) {
      return {Symbols.person_off};
    } else if (length == 1) {
      return {};
    }

    return permissions
        .where((e) => e != UserPermission.approved)
        .sorted((p1, p2) => p1.index.compareTo(p2.index))
        .map((e) => e.icon)
        .toSet();
  }

  PermissionsSet validated() {
    return PermissionsSet.fromSet({
      for (final permission in this)
        if (containsAll(permission.requires)) permission,
    });
  }
}

List<Json> permissionsSetToJson(PermissionsSet data) =>
    data.map((e) => {'permission': e.name}).toList();
PermissionsSet permissionsSetFromJson(dynamic data) => PermissionsSet.parse(
  (data as List?)
          ?.cast<Map<dynamic, dynamic>>()
          .map((o) => o['permission'])
          .toSet()
          .cast() ??
      {},
);
