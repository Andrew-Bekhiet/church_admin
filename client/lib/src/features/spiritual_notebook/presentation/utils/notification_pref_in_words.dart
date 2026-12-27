import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';

extension NotificationPrefInWords on NotificationPref {
  /// What the servant reads for [kind]; the Core sends the kind only.
  String labelIn(Translations texts) => switch (kind) {
    'tree_reminder' => texts.notebookAccount.notifications.kind.treeReminder,
    'level_up' => texts.notebookAccount.notifications.kind.levelUp,
    'medal' => texts.notebookAccount.notifications.kind.medal,
    'link' => texts.notebookAccount.notifications.kind.link,
    'encouragement' => texts.notebookAccount.notifications.kind.encouragement,
    'rule_changed' => texts.notebookAccount.notifications.kind.ruleChanged,
    'level_changed' => texts.notebookAccount.notifications.kind.levelChanged,
    'communion_reminder' =>
      texts.notebookAccount.notifications.kind.communionReminder,
    'confession_reminder' =>
      texts.notebookAccount.notifications.kind.confessionReminder,
    'item_reminder' => texts.notebookAccount.notifications.kind.itemReminder,
    'library' => texts.notebookAccount.notifications.kind.library,
    'edit_request' => texts.notebookAccount.notifications.kind.editRequest,
    'fast_reminder' => texts.notebookAccount.notifications.kind.fastReminder,
    _ => texts.notebookAccount.notifications.unknownKind,
  };
}
