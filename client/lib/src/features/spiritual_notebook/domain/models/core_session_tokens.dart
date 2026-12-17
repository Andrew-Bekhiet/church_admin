import 'package:freezed_annotation/freezed_annotation.dart';

part 'core_session_tokens.freezed.dart';

/// No `toString` of its own, so the tokens never reach a log.
@Freezed(copyWith: false, toStringOverride: false)
class CoreSessionTokens with _$CoreSessionTokens {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final String accountId;
  final String firebaseUid;

  const CoreSessionTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.accountId,
    required this.firebaseUid,
  });

  bool expiresWithin(Duration threshold, {required DateTime now}) =>
      now.add(threshold).isAfter(expiresAt);

  bool isIssuedTo(String? uid) => uid != null && uid == firebaseUid;
}
