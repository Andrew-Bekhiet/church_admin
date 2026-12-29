import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_pref.freezed.dart';
part 'notification_pref.g.dart';

@coreModel
@coreFromAndToJson
class NotificationPref with _$NotificationPref {
  @JsonKey(defaultValue: '')
  final String kind;

  @JsonKey(defaultValue: false)
  final bool enabled;

  /// Written only when it has one.
  @JsonKey(includeIfNull: false)
  final String? time;

  /// What the servant reads for [kind]; the Core sends the kind only.
  String get label =>
      NotificationKind.maybeFromWire(kind)?.label ??
      t.notebookAccount.notifications.unknownKind;

  const NotificationPref({
    required this.kind,
    required this.enabled,
    this.time,
  });

  factory NotificationPref.fromJson(Json json) =>
      _$NotificationPrefFromJson(json);

  /// The switch as the Core takes it in `PUT …/notification-prefs`.
  Json toWriteJson() => _$NotificationPrefToJson(this);
}
