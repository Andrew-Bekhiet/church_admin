import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_count_noun.dart';

extension StreakInWords on int {
  /// «٣ أيام ورا بعض»: a streak of this many days, with Arabic's count
  /// words.
  String get streakInWords => switch (this) {
    1 => t.notebook.streak.first,
    ArabicCountNoun.dualCount => t.notebook.streak.two,
    <= ArabicCountNoun.largestPluralCount => t.notebook.streak.few(
      days: this,
    ),
    _ => t.notebook.streak.many(days: this),
  };
}
