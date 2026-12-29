import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Whose notebook a profile is to the signed-in account (`role` of
/// `GET /v1/profiles`): a servant's own one is always `self`.
@coreEnum
enum CoreProfileRole {
  self('self'),
  guardian('guardian');

  final String wireName;

  const CoreProfileRole(this.wireName);
}
