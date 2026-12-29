import 'package:json_annotation/json_annotation.dart';

@JsonEnum(valueField: 'key')
enum DataCheckRule {
  hasFamilyAdmin('has_family_admin'),
  hasNonAdminMember('has_non_admin_member'),
  hasAddress('has_address'),
  hasArea('has_area'),
  hasStreet('has_street'),
  hasSpecialLandmark('has_special_landmark'),
  specialLandmarkIsShort('special_landmark_is_short'),
  specialLandmarkIsNotAFullAddress('special_landmark_is_not_a_full_address'),
  unknown('unknown');

  final String key;

  const DataCheckRule(this.key);
}
