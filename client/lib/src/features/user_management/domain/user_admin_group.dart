import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_group_kind.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_subgroup.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class UserAdminGroup with Equatable {
  static List<UserAdminGroup> groupUsers(List<User> users) {
    final automatedAccounts = users
        .where((u) => u.userType.isAutomated)
        .toList();
    final humans = users.where((u) => u.userType.isHuman);
    final superAdmins = humans.where((u) => u.permissions.isSuperAdmin);
    final byScope = <ViewableWithIDAndImage, List<AdminOnData>>{};
    final unscoped = <User>[];

    for (final user in humans) {
      final scopedAdminOn = user.adminOn?.where(_hasAreaOrService) ?? [];

      if (scopedAdminOn.isEmpty && !user.permissions.isSuperAdmin) {
        unscoped.add(user);
        continue;
      }

      for (final adminOn in scopedAdminOn) {
        final scopeKey = switch (adminOn) {
          AdminOnData(:final area?) => area,
          AdminOnData(:final service?) => service,
          _ => throw ArgumentError('AdminOnData has no area or service'),
        };

        byScope
            .putIfAbsent(scopeKey, () => [])
            .add(adminOn.copyWith(user: user));
      }
    }

    return [
      if (superAdmins.isNotEmpty)
        UserAdminGroup.ofKind(
          UserAdminGroupKind.superAdmins,
          users: superAdmins.toList(),
        ),
      ...byScope.entries
          .map((e) => UserAdminGroup._forScope(e.key, e.value))
          .sorted(_compareByKindThenTitle),
      if (unscoped.isNotEmpty)
        UserAdminGroup.ofKind(UserAdminGroupKind.unscoped, users: unscoped),
      if (automatedAccounts.isNotEmpty)
        UserAdminGroup.ofKind(
          UserAdminGroupKind.automatedAccounts,
          users: automatedAccounts,
        ),
    ];
  }

  static bool _hasAreaOrService(AdminOnData adminOn) =>
      adminOn.area != null || adminOn.service != null;

  static int _compareByKindThenTitle(UserAdminGroup a, UserAdminGroup b) {
    final byKind = a.kind.index.compareTo(b.kind.index);
    if (byKind != 0) return byKind;

    return a.title.compareTo(b.title);
  }

  static List<UserAdminSubgroup> _subgroupsByStudyYear(
    List<AdminOnData> adminOn,
  ) {
    final byStudyYearOrder = adminOn.groupListsBy(
      (a) => a.serviceStudyYearData?.order,
    );

    int nullStudyYearsFirst(int? a, int? b) => switch ((a, b)) {
      (null, null) => 0,
      (null, _) => -1,
      (_, null) => 1,
      (final a?, final b?) => a.compareTo(b),
    };

    return byStudyYearOrder.entries
        .sortedByCompare((e) => e.key, nullStudyYearsFirst)
        .map(
          (e) {
            final studyYear = e.value.first.serviceStudyYearData;

            return UserAdminSubgroup(
              title:
                  studyYear?.name ??
                  t.userManagement.adminGroups.everyStudyYear,
              users: _distinctUsers(e.value),
            );
          },
        )
        .toList();
  }

  static List<User> _distinctUsers(List<AdminOnData> adminOn) =>
      EqualitySet<User>.from(
        EqualityBy((u) => u.uid),
        adminOn.map((a) => a.user).nonNulls,
      ).toList();

  final UserAdminGroupKind kind;
  final ViewableWithIDAndImage? scope;
  final List<UserAdminSubgroup> subgroups;

  String get key => scope?.id ?? kind.name;

  String get title => scope?.name ?? kind.title ?? '';

  int get userCount => subgroups.map((s) => s.users.length).sum;

  @override
  List<Object?> get props => [kind, scope, subgroups];

  const UserAdminGroup({
    required this.kind,
    required this.subgroups,
    this.scope,
  });

  UserAdminGroup.ofKind(this.kind, {required List<User> users})
    : scope = null,
      subgroups = [UserAdminSubgroup(users: users)];

  factory UserAdminGroup._forScope(
    ViewableWithIDAndImage scope,
    List<AdminOnData> adminOn,
  ) => switch (scope) {
    Service() => UserAdminGroup(
      kind: UserAdminGroupKind.service,
      scope: scope,
      subgroups: _subgroupsByStudyYear(adminOn),
    ),
    _ => UserAdminGroup(
      kind: UserAdminGroupKind.area,
      scope: scope,
      subgroups: [UserAdminSubgroup(users: _distinctUsers(adminOn))],
    ),
  };
}
