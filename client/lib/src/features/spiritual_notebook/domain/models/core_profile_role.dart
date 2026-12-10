import 'package:json_annotation/json_annotation.dart';

/// Whose notebook a profile is to the signed-in account (`role` of
/// `GET /v1/profiles`): a servant's own one is always `self`.
@JsonEnum(valueField: 'wireName')
enum CoreProfileRole {
  self('self'),
  guardian('guardian');

  final String wireName;

  const CoreProfileRole(this.wireName);
}
