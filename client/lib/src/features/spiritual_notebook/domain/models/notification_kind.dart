import 'package:collection/collection.dart';

/// What the Core lets a servant switch notifications off for.
enum NotificationKind {
  treeReminder('tree_reminder'),
  levelUp('level_up'),
  medal('medal'),
  link('link'),
  encouragement('encouragement'),
  ruleChanged('rule_changed'),
  levelChanged('level_changed'),
  communionReminder('communion_reminder'),
  confessionReminder('confession_reminder'),
  itemReminder('item_reminder'),
  library('library'),
  editRequest('edit_request'),
  fastReminder('fast_reminder');

  static NotificationKind? maybeFromWire(String? wireName) =>
      values.firstWhereOrNull((known) => known.wireName == wireName);

  final String wireName;

  const NotificationKind(this.wireName);
}
