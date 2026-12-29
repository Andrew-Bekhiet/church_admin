import 'package:church_admin/src/core/utils/typedefs.dart';

class LoggingUser {
  final String id;
  final String firebaseUid;
  final bool emailVerified;
  final Json claims;
  final List<String> permissions;
  final List<Json> adminOn;
  final String? email;
  final String? name;

  Json get properties => {
    'firebaseUid': firebaseUid,
    'emailVerified': emailVerified,
    'claims': claims,
    'permissions': permissions,
    'adminOn': adminOn,
  };

  const LoggingUser({
    required this.id,
    required this.firebaseUid,
    this.emailVerified = false,
    this.claims = const {},
    this.permissions = const [],
    this.adminOn = const [],
    this.email,
    this.name,
  });

  Json toJson() => {
    'id': id,
    'email': email,
    'name': name,
    ...properties,
  };
}
