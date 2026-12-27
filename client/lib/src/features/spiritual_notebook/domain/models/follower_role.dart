import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// Why someone follows the servant's notebook (`role` of `…/followers`).
@coreEnum
enum FollowerRole {
  priest('priest'),
  serviceLeader('service_leader'),
  servant('servant');

  final String wireName;

  String get label => t.notebookAccount.followers.role(role: this);

  const FollowerRole(this.wireName);
}
