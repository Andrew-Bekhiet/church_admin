import 'package:equatable/equatable.dart';

class CoreSessionTokens extends Equatable {
  static const int _defaultExpiresInSeconds = 900;

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final String accountId;
  final String firebaseUid;

  @override
  List<Object?> get props => [
    accessToken,
    refreshToken,
    expiresAt,
    accountId,
    firebaseUid,
  ];

  const CoreSessionTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.accountId,
    required this.firebaseUid,
  });

  factory CoreSessionTokens.fromJson(
    Map<String, dynamic> json, {
    required DateTime now,
    required String firebaseUid,
  }) {
    final expiresIn =
        (json['expires_in'] as num?)?.toInt() ?? _defaultExpiresInSeconds;

    return CoreSessionTokens(
      accessToken: json['access_token']?.toString() ?? '',
      refreshToken: json['refresh_token']?.toString() ?? '',
      expiresAt: now.add(Duration(seconds: expiresIn)),
      accountId: json['account_id']?.toString() ?? '',
      firebaseUid: firebaseUid,
    );
  }

  bool expiresWithin(Duration threshold, {required DateTime now}) =>
      now.add(threshold).isAfter(expiresAt);

  bool isIssuedTo(String? uid) => uid != null && uid == firebaseUid;
}
