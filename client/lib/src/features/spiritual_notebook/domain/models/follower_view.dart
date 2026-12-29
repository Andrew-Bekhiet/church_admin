import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'follower_view.freezed.dart';
part 'follower_view.g.dart';

/// Someone who follows the servant's notebook (`GET …/followers`).
@coreModel
@coreFromJson
class FollowerView with _$FollowerView {
  static Object? _knownPermissions(Map<dynamic, dynamic> json, String key) =>
      CoreJson.list(json, key)
          ?.where(
            (raw) => CoreServantPermission.values.any(
              (permission) => permission.wireName == raw,
            ),
          )
          .toList();

  @JsonKey(defaultValue: '')
  final String name;

  /// A role this version does not know is a servant's.
  @JsonKey(
    defaultValue: FollowerRole.servant,
    unknownEnumValue: FollowerRole.servant,
  )
  final FollowerRole role;

  /// What he may do; one this version does not know is left out.
  @JsonKey(
    readValue: _knownPermissions,
    defaultValue: <CoreServantPermission>[],
  )
  final List<CoreServantPermission> permissions;

  /// When he last looked at the notebook; null when he never did.
  @JsonKey(fromJson: CoreJson.time)
  final DateTime? lastViewedAt;

  String get roleLabel => role.label;

  bool get readsSharedAnswers =>
      permissions.contains(CoreServantPermission.view);

  /// What he may do with the notebook, in words.
  String get permissionsLabel => [
    for (final permission in permissions)
      switch (permission) {
        CoreServantPermission.view =>
          t.notebookAccount.followers.permission.view,
        CoreServantPermission.setRule =>
          t.notebookAccount.followers.permission.setRule,
        CoreServantPermission.followServants =>
          t.notebookAccount.followers.permission.followServants,
      },
  ].join(' · ');

  /// When he last looked, as a Cairo day.
  String get lastViewedLabel => switch (lastViewedAt) {
    final viewedAt? => t.notebookAccount.followers.lastViewed(
      date: CairoDay.of(viewedAt).wire.leftToRightDate,
    ),
    null => t.notebookAccount.followers.neverViewed,
  };

  const FollowerView({
    required this.name,
    required this.role,
    required this.permissions,
    this.lastViewedAt,
  });

  factory FollowerView.fromJson(Json json) => _$FollowerViewFromJson(json);
}
