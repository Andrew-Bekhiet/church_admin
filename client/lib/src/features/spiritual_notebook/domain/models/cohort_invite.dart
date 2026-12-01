import 'package:equatable/equatable.dart';

class CohortInvite extends Equatable {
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
}
