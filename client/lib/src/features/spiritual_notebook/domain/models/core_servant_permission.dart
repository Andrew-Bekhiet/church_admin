import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// What a servant may do on a cohort in the Core, as the backend sync grants
/// it from his Church Admin permissions.
@coreEnum
enum CoreServantPermission {
  /// Follow the progress of the cohort's members.
  view('view'),

  /// Change their rule and level.
  setRule('set_rule'),

  /// Follow the servants of the cohorts under a service.
  followServants('follow_servants');

  final String wireName;

  const CoreServantPermission(this.wireName);
}
