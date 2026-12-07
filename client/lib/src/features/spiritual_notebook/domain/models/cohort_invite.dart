import 'package:equatable/equatable.dart';

/// A class invite (church-admin.md §A9): a person who fills the makhdoum
/// app's join form from it joins the class at once.
class CohortInvite extends Equatable {
  /// The makhdoum app's link host, from `--dart-define=APP_LINK_DOMAIN`.
  static const String appLinkDomain = String.fromEnvironment(
    'APP_LINK_DOMAIN',
  );

  static const _invitePathSegment = 'c';

  final String token;
  final DateTime? expiresAt;

  @override
  List<Object?> get props => [token, expiresAt];

  const CohortInvite({
    required this.token,
    this.expiresAt,
  });

  factory CohortInvite.fromJson(Map<String, dynamic> json) {
    final rawExpiresAt = json['expires_at']?.toString();

    return CohortInvite(
      token: json['token']?.toString() ?? '',
      expiresAt: rawExpiresAt != null ? DateTime.tryParse(rawExpiresAt) : null,
    );
  }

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
