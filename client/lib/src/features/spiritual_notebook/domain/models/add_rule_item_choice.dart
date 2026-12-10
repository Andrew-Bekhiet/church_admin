/// The three kinds of item «+ بند» offers.
enum AddRuleItemChoice {
  /// An item of the stage's program not in the list yet.
  program('بند من القانون'),

  /// A title the servant writes.
  custom('بند حر'),

  /// A book of the Bible, from chapter to chapter.
  reading('قراية من الكتاب');

  final String label;

  const AddRuleItemChoice(this.label);
}
