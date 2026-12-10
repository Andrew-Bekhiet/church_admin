import 'package:json_annotation/json_annotation.dart';

/// Why someone follows the servant's notebook (`role` of `…/followers`).
@JsonEnum(valueField: 'wireName')
enum FollowerRole {
  priest('priest', 'الأب الكاهن'),
  serviceLeader('service_leader', 'أمين الخدمة'),
  servant('servant', 'خادم');

  final String wireName;
  final String label;

  const FollowerRole(this.wireName, this.label);
}
