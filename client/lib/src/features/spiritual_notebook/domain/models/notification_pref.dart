import 'package:equatable/equatable.dart';

class NotificationPref extends Equatable {
  final String kind;
  final bool enabled;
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

  @override
  List<Object?> get props => [kind, enabled, time];

  const NotificationPref({
    required this.kind,
    required this.enabled,
    this.time,
  });

  factory NotificationPref.fromJson(Map<String, dynamic> json) =>
      NotificationPref(
        kind: json['kind']?.toString() ?? '',
        enabled: json['enabled'] == true,
        time: json['time']?.toString(),
      );

  Map<String, dynamic> toWriteJson() => {
    'kind': kind,
    'enabled': enabled,
    if (time case final value?) 'time': value,
  };
}
