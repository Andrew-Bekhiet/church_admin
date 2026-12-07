/// Which members of a cohort the list shows.
enum ServantCohortFilter {
  all('الكل'),
  needsFollowUp('محتاجين متابعة'),
  thirsty('شجرتهم عطشانة'),
  notLinked('لسه مفعّلوش');

  final String label;

  const ServantCohortFilter(this.label);
}
