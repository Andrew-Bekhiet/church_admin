import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// Someone who follows the servant's notebook (`GET …/followers`).
class FollowerView extends Equatable {
  final String name;
  final String role;
  final List<String> permissions;

  /// When he last looked at the notebook; null when he never did.
  final DateTime? lastViewedAt;

  String get roleLabel => switch (role) {
    'priest' => 'الأب الكاهن',
    'service_leader' => 'أمين الخدمة',
    _ => 'خادم',
  };

  /// What he may do with the notebook, in words.
  String get permissionsLabel => [
    for (final permission in permissions)
      switch (permission) {
        'view' => 'بيشوف نوتتك',
        'set_rule' => 'بيحدد قانونك',
        _ => 'صلاحية تانية',
      },
  ].join(' · ');

  /// When he last looked, as a Cairo day.
  String get lastViewedLabel => switch (lastViewedAt) {
    final viewedAt? => 'آخر مرة بص: ${CairoDay.of(viewedAt).wire}',
    null => 'لسه مبصّش على نوتتك',
  };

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
