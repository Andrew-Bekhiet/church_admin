import 'package:collection/collection.dart';

/// Why someone follows the servant's notebook (`role` of `…/followers`).
enum FollowerRole {
  priest('priest', 'الأب الكاهن'),
  serviceLeader('service_leader', 'أمين الخدمة'),
  servant('servant', 'خادم');

  static FollowerRole fromWire(String? raw) =>
      values.firstWhereOrNull((role) => role.wireName == raw) ??
      FollowerRole.servant;

  final String wireName;
  final String label;

  const FollowerRole(this.wireName, this.label);
}
