import 'package:collection/collection.dart';

/// What the Core lets a servant switch notifications off for.
enum NotificationKind {
  treeReminder('tree_reminder', 'تذكير لما شجرتك تعطش'),
  levelUp('level_up', 'لما توصل لمستوى جديد'),
  medal('medal', 'لما تاخد وسام'),
  link('link', 'طلبات الربط'),
  encouragement('encouragement', 'التشجيع'),
  ruleChanged('rule_changed', 'لما قانونك يتغير'),
  levelChanged('level_changed', 'لما مستواك يتغير'),
  communionReminder('communion_reminder', 'تذكير التناول'),
  confessionReminder('confession_reminder', 'تذكير الاعتراف'),
  itemReminder('item_reminder', 'تذكيرات بنود القانون'),
  library('library', 'الكتب الجديدة في المكتبة'),
  editRequest('edit_request', 'طلبات تعديل البيانات'),
  fastReminder('fast_reminder', 'تذكير الصوم');

  static NotificationKind? maybeFromWire(String? wireName) =>
      values.firstWhereOrNull((known) => known.wireName == wireName);

  final String wireName;
  final String label;

  const NotificationKind(this.wireName, this.label);
}
