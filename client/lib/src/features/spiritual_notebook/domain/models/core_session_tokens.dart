import 'package:equatable/equatable.dart';

class CoreSessionTokens extends Equatable {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final String accountId;

  @override
  List<Object?> get props => [accessToken, refreshToken, expiresAt, accountId];

  const CoreSessionTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.accountId,
  });

  factory CoreSessionTokens.fromJson(
    Map<String, dynamic> json, {
    required DateTime now,
  }) {
    final expiresIn = (json['expires_in'] as num?)?.toInt() ?? 900;

    return CoreSessionTokens(
      accessToken: json['access_token']?.toString() ?? '',
      refreshToken: json['refresh_token']?.toString() ?? '',
      expiresAt: now.add(Duration(seconds: expiresIn)),
      accountId: json['account_id']?.toString() ?? '',
    );
  }

  bool expiresWithin(Duration threshold, {required DateTime now}) =>
      now.add(threshold).isAfter(expiresAt);
}
