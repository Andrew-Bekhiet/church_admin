import 'package:collection/collection.dart';

/// Whose notebook a profile is to the signed-in account (`role` of
/// `GET /v1/profiles`): a servant's own one is always `self`.
enum CoreProfileRole {
  self('self'),
  guardian('guardian');

  static CoreProfileRole fromWire(String? raw) =>
      values.firstWhereOrNull((role) => role.wireName == raw) ??
      CoreProfileRole.self;

  final String wireName;

  const CoreProfileRole(this.wireName);
}
