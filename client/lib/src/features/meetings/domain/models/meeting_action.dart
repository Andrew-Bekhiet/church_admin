enum MeetingAction {
  archive('archive'),
  restore('restore'),
  setDefault('default_set');

  final String analyticsName;

  const MeetingAction(this.analyticsName);
}
