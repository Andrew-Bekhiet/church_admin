import 'package:church_admin/church_admin.dart';

/// Why someone follows the servant's notebook (`role` of `…/followers`).
@coreEnum
enum FollowerRole {
  priest('priest', 'الأب الكاهن'),
  serviceLeader('service_leader', 'أمين الخدمة'),
  servant('servant', 'خادم');

  final String wireName;
  final String label;

  const FollowerRole(this.wireName, this.label);
}
