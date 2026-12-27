import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';

extension GroupRuleInWords on GroupRule {
  /// Its first day and, when it has one, its last («من ٢٠٢٦/١٢/١ لحد …»).
  String datesIn(Translations texts) => [
    texts.notebookRules.groupRuleCard.starts(start: startsOn.leftToRightDate),
    if (endsOn case final endsOn?)
      texts.notebookRules.groupRuleCard.until(end: endsOn.leftToRightDate),
  ].join(' ');

  /// What its next version changes from that version's first day: its kind
  /// («من ٢٠٢٦/١٢/١١: قانون كامل»), or «بنود جديدة» when it keeps the kind;
  /// none without a next version.
  String? nextIn(Translations texts) {
    final next = this.next;
    if (next == null) return null;
    final nextMode = next.mode ?? mode;

    return texts.notebookRules.groupRuleCard.next(
      date: next.effectiveDate.leftToRightDate,
      change: nextMode == (current.mode ?? mode)
          ? texts.notebookRules.groupRuleCard.newItems
          : texts.notebookRules.groupRules.mode(mode: nextMode),
    );
  }
}
