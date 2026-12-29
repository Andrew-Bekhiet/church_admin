import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// What the signed-in user may do in the Core, worked out from his Church
/// Admin grants the same way the backend sync sends them to the Core
/// (`server/firebase/functions/src/khen_etfi`):
///
/// - `readAllData` + `writeAllData` + `manageAllUsers`: the priest's role,
///   every permission on every cohort;
/// - `readAllData` (+ `writeAllData`): `view` (+ `set_rule`) on every cohort;
/// - each `adminOn` service or group: `view`, plus `set_rule` with
///   `*AllowEdit` and `follow_servants` with `*AdminOnUsers`, also on the
///   classes and the servants cohort under it.
///
/// The Core still has the last word (403 `forbidden`); this only hides what
/// would be refused.
class CoreUserRole extends Equatable {
  static const none = CoreUserRole(
    isPriest: false,
    churchWide: {},
    byCohortRef: {},
  );

  /// Holds the priest's role: adds and removes library books, sets anyone's
  /// rule and level, and follows every servant.
  final bool isPriest;

  /// Permissions on every cohort of the church.
  final Set<CoreServantPermission> churchWide;

  /// Permissions on one service or group, by its Core `ref`.
  final Map<String, Set<CoreServantPermission>> byCohortRef;

  /// Holds a grant the sync sends, so the Core knows him as a servant: the
  /// home reaches the Core for him alone, and he has classes to review
  /// requests for, and the library.
  bool get isServant => churchWide.isNotEmpty || byCohortRef.isNotEmpty;

  @override
  List<Object?> get props => [isPriest, churchWide, byCohortRef];

  const CoreUserRole({
    required this.isPriest,
    required this.churchWide,
    required this.byCohortRef,
  });

  /// The role [user] holds; [none] without an approved human user linked to
  /// a person, as the sync sends nothing for him.
  factory CoreUserRole.of(User? user) {
    if (user == null ||
        user.person == null ||
        user.userType.isAutomated ||
        !user.permissions.approved) {
      return none;
    }

    final permissions = user.permissions;
    final readsAll = permissions.readAllData;
    final writesAll = readsAll && permissions.writeAllData;
    final isPriest = writesAll && permissions.manageAllUsers;
    final grants = [
      for (final adminOn in user.adminOn ?? const <AdminOnData>[])
        if (adminOn.service case final service?)
          (
            ref: '${CoreCohort.serviceRefPrefix}${service.id}',
            permissions: {
              CoreServantPermission.view,
              if (adminOn.serviceAllowEdit ?? false)
                CoreServantPermission.setRule,
              if (adminOn.serviceAdminOnUsers ?? false)
                CoreServantPermission.followServants,
            },
          )
        else if (adminOn.group case final group?)
          (
            ref: '${CoreCohort.groupRefPrefix}${group.id}',
            permissions: {
              CoreServantPermission.view,
              if (adminOn.groupAllowEdit ?? false)
                CoreServantPermission.setRule,
              if (adminOn.groupAdminOnUsers ?? false)
                CoreServantPermission.followServants,
            },
          ),
    ];

    return CoreUserRole(
      isPriest: isPriest,
      churchWide: isPriest
          ? CoreServantPermission.values.toSet()
          : {
              if (readsAll) CoreServantPermission.view,
              if (writesAll) CoreServantPermission.setRule,
            },
      byCohortRef: grants.groupFoldBy(
        (grant) => grant.ref,
        (held, grant) => {...?held, ...grant.permissions},
      ),
    );
  }

  /// Permissions on [cohort]: the church-wide ones, its own, and its parent
  /// service's (a class, or the servants of a service).
  Set<CoreServantPermission> permissionsOn(CoreCohort cohort) => {
    ...churchWide,
    ...?byCohortRef[cohort.ref],
    if (cohort.parentRef case final parentRef?) ...?byCohortRef[parentRef],
  };

  bool can(CoreServantPermission permission, CoreCohort cohort) =>
      permissionsOn(cohort).contains(permission);

  bool canSetRuleOf(CoreCohort cohort) => cohort.isServantsCohort
      ? isPriest
      : can(CoreServantPermission.setRule, cohort);

  bool canFollowServantsCohort(CoreCohort cohort) =>
      cohort.isServantsCohort &&
      can(CoreServantPermission.followServants, cohort);
}
