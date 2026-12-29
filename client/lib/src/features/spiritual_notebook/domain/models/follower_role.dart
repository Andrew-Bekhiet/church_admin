import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Why someone follows the servant's notebook (`role` of `…/followers`).
@coreEnum
enum FollowerRole {
  priest('priest'),
  serviceLeader('service_leader'),
  servant('servant');

  final String wireName;

  const FollowerRole(this.wireName);
}
