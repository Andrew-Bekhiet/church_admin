import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'cohort_invite.freezed.dart';
part 'cohort_invite.g.dart';

/// A class invite: a person who fills the makhdoum app's join form from it
/// joins the class at once.
@coreModel
@coreFromJson
class CohortInvite with _$CohortInvite {
  /// The makhdoum app's link host, from `--dart-define=APP_LINK_DOMAIN`.
  static const String appLinkDomain = String.fromEnvironment(
    'APP_LINK_DOMAIN',
  );

  static const _invitePathSegment = 'c';

  @JsonKey(defaultValue: '')
  final String token;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? expiresAt;

  const CohortInvite({
    required this.token,
    this.expiresAt,
  });

  factory CohortInvite.fromJson(Json json) => _$CohortInviteFromJson(json);

  /// What to put in the QR code and to share: the link that opens the
  /// makhdoum app's join form, `https://<domain>/c/<token>`, or the token
  /// alone when no [domain] is set (it can still be pasted in the app).
  String shareableOn(String domain) => domain.isEmpty
      ? token
      : Uri(
          scheme: 'https',
          host: domain,
          pathSegments: [_invitePathSegment, token],
        ).toString();
}
