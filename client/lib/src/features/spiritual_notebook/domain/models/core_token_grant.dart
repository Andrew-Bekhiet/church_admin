import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:json_annotation/json_annotation.dart';

part 'core_token_grant.g.dart';

/// The Core's answer to an exchange or a refresh: the session it opened,
/// before the app knows when it ends and whose it is.
@coreFromJson
class CoreTokenGrant {
  static const int _defaultExpiresInSeconds = 900;

  @JsonKey(defaultValue: '')
  final String accessToken;

  @JsonKey(defaultValue: '')
  final String refreshToken;

  /// How many seconds the access token lasts.
  @JsonKey(defaultValue: _defaultExpiresInSeconds)
  final int expiresIn;

  @JsonKey(defaultValue: '')
  final String accountId;

  const CoreTokenGrant({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.accountId,
  });

  factory CoreTokenGrant.fromJson(Json json) => _$CoreTokenGrantFromJson(json);

  /// The session granted to [firebaseUid] at [now].
  CoreSessionTokens sessionFor(String firebaseUid, {required DateTime now}) =>
      CoreSessionTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresAt: now.add(Duration(seconds: expiresIn)),
        accountId: accountId,
        firebaseUid: firebaseUid,
      );
}
