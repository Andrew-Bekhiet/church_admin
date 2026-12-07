/// Which members of a cohort the list shows.
enum ServantCohortFilter {
  all('الكل'),
  thirsty('عطشانين'),
  notCompletedToday('ما كمّلوش النهارده'),
  needsFollowUp('محتاجين متابعة'),
  notLinked('لسه مفعّلوش');

  final String label;

  const ServantCohortFilter(this.label);
}
