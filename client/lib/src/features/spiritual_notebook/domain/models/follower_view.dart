import 'package:equatable/equatable.dart';

class FollowerView extends Equatable {
  final String name;
  final String role;
  final List<String> permissions;
  final DateTime? lastViewedAt;

  @override
  List<Object?> get props => [name, role, permissions, lastViewedAt];

  const FollowerView({
    required this.name,
    required this.role,
    required this.permissions,
    this.lastViewedAt,
  });

  factory FollowerView.fromJson(Map<String, dynamic> json) {
    final rawPermissions = json['permissions'];
    final rawLastViewedAt = json['last_viewed_at']?.toString();

    return FollowerView(
      name: json['name']?.toString() ?? '',
      role: json['role']?.toString() ?? 'servant',
      permissions: rawPermissions is List
          ? rawPermissions.map((e) => e.toString()).toList()
          : const [],
      lastViewedAt: rawLastViewedAt != null
          ? DateTime.tryParse(rawLastViewedAt)
          : null,
    );
  }
}
