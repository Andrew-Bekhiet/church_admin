/// Where a class's or service's rule stands on a day: the sections of
/// «قانون <الفصل>».
enum GroupRuleStatus {
  active('شغال دلوقتي'),
  upcoming('جاي'),
  ended('خلص');

  final String label;

  const GroupRuleStatus(this.label);
}
