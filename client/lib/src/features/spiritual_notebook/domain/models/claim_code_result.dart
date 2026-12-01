import 'package:equatable/equatable.dart';

class ClaimCodeResult extends Equatable {
  final String code;
  final DateTime? expiresAt;

  @override
  List<Object?> get props => [code, expiresAt];

  const ClaimCodeResult({
    required this.code,
    this.expiresAt,
  });

  factory ClaimCodeResult.fromJson(Map<String, dynamic> json) {
    final rawExpiresAt = json['expires_at']?.toString();

    return ClaimCodeResult(
      code: json['code']?.toString() ?? '',
      expiresAt: rawExpiresAt != null ? DateTime.tryParse(rawExpiresAt) : null,
    );
  }
}
