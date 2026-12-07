import 'package:church_admin/church_admin.dart';

enum CorePushCode {
  followUp('coreFollowUp', HomeTab.servantClass),
  linkRequest('coreLinkRequest', HomeTab.servantRequests),
  editRequest('coreEditRequest', HomeTab.servantRequests),
  levelUp('coreLevelUp', HomeTab.servantNotebook),
  medal('coreMedal', HomeTab.servantNotebook),
  ruleChanged('coreRuleChanged', HomeTab.servantNotebook),
  notification('coreNotification', HomeTab.servantAccount);

  final String wire;
  final HomeTab tab;

  const CorePushCode(this.wire, this.tab);
}
