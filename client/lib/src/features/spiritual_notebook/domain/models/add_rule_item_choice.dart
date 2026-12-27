import 'package:church_admin/src/core/l10n/strings.g.dart';

enum AddRuleItemChoice {
  /// An item of the stage's program not in the list yet.
  program,

  /// A title the servant writes.
  custom,

  /// A book of the Bible, from chapter to chapter.
  reading,

  /// A question answered in writing.
  question,

  /// Verses of a chapter, a few a day.
  verses;

  String get label => t.notebookRules.addItem.choice(choice: this);
}
