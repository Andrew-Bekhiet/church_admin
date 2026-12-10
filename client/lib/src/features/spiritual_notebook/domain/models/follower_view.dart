import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// Someone who follows the servant's notebook (`GET …/followers`).
class FollowerView extends Equatable {
  final String name;
  final FollowerRole role;
  final List<CoreServantPermission> permissions;

  /// When he last looked at the notebook; null when he never did.
  final DateTime? lastViewedAt;

  String get roleLabel => role.label;

  /// What he may do with the notebook, in words.
  String get permissionsLabel => [
    for (final permission in permissions)
      switch (permission) {
        CoreServantPermission.view => 'بيشوف نوتتك',
        CoreServantPermission.setRule => 'بيحدد قانونك',
        CoreServantPermission.followServants => 'بيتابع الخدام',
      },
  ].join(' · ');

  /// When he last looked, as a Cairo day.
  String get lastViewedLabel => switch (lastViewedAt) {
    final viewedAt? =>
      'آخر مرة بص: ${CairoDay.of(viewedAt).wire.leftToRightDate}',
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
      role: FollowerRole.fromWire(json['role']?.toString()),
      permissions: rawPermissions is List
          ? [
              for (final raw in rawPermissions)
                if (CoreServantPermission.tryParse(raw?.toString())
                    case final permission?)
                  permission,
            ]
          : const [],
      lastViewedAt: rawLastViewedAt != null
          ? DateTime.tryParse(rawLastViewedAt)
          : null,
    );
  }
}
