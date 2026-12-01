enum ServantClassFilter {
  all('الكل'),
  needsFollowUp('محتاجين متابعة'),
  thirsty('شجرتهم عطشانة'),
  notLinked('لسه مفعّلوش');

  final String label;

  const ServantClassFilter(this.label);
}
