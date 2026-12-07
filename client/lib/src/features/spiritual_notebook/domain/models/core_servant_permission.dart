import 'package:collection/collection.dart';

/// What a servant may do on a cohort in the Core (church-admin.md §A2, §B5).
enum CoreServantPermission {
  /// Follow the progress of the cohort's members.
  view('view'),

  /// Change their rule and level.
  setRule('set_rule'),

  /// Follow the servants of the cohorts under a service.
  followServants('follow_servants');

  /// Null for a permission this version does not know.
  static CoreServantPermission? tryParse(String? raw) =>
      values.firstWhereOrNull((permission) => permission.wireName == raw);

  final String wireName;

  const CoreServantPermission(this.wireName);
}
