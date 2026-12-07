enum CorePushCode {
  followUp('coreFollowUp'),
  linkRequest('coreLinkRequest'),
  editRequest('coreEditRequest'),
  levelUp('coreLevelUp'),
  medal('coreMedal'),
  ruleChanged('coreRuleChanged'),
  notification('coreNotification');

  final String wire;

  const CorePushCode(this.wire);
}
