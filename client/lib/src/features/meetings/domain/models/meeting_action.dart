enum MeetingAction {
  archive('archive'),
  restore('restore'),
  setDefault('default_set'),
  returnDefault('default_returned');

  final String analyticsName;

  const MeetingAction(this.analyticsName);
}
