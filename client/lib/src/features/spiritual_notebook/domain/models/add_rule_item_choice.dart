enum AddRuleItemChoice {
  /// An item of the stage's program not in the list yet.
  program('بند من القانون'),

  /// A title the servant writes.
  custom('بند حر'),

  /// A book of the Bible, from chapter to chapter.
  reading('قراية من الكتاب'),

  /// A question answered in writing.
  question('سؤال تأمل'),

  /// Verses of a chapter, a few a day.
  verses('آيات');

  final String label;

  const AddRuleItemChoice(this.label);
}
