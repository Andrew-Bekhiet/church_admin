import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_pref.freezed.dart';
part 'notification_pref.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(fieldRename: FieldRename.snake)
class NotificationPref with _$NotificationPref {
  @JsonKey(defaultValue: '')
  final String kind;

  @JsonKey(defaultValue: false)
  final bool enabled;

  /// Written only when it has one.
  @JsonKey(includeIfNull: false)
  final String? time;

  /// What the servant reads for [kind]; the Core sends the kind only.
  String get label => switch (kind) {
    'tree_reminder' => 'تذكير لما شجرتك تعطش',
    'level_up' => 'لما توصل لمستوى جديد',
    'medal' => 'لما تاخد وسام',
    'link' => 'طلبات الربط',
    'encouragement' => 'التشجيع',
    'rule_changed' => 'لما قانونك يتغير',
    'level_changed' => 'لما مستواك يتغير',
    'communion_reminder' => 'تذكير التناول',
    'confession_reminder' => 'تذكير الاعتراف',
    'item_reminder' => 'تذكيرات بنود القانون',
    'library' => 'الكتب الجديدة في المكتبة',
    'edit_request' => 'طلبات تعديل البيانات',
    'fast_reminder' => 'تذكير الصوم',
    _ => 'تنبيهات تانية',
  };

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
