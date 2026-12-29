import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_cohort_kind_in_words.dart';

extension GroupRuleInWords on GroupRule {
  String titleIn(Translations texts) => cohortName.isEmpty
      ? texts.notebookRules.groupRules.single
      : texts.notebookRules.ruleName.named(name: cohortName);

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
      change: nextMode == currentMode
          ? texts.notebookRules.groupRuleCard.newItems
          : texts.notebookRules.groupRules.mode(mode: nextMode),
    );
  }

  /// Where it comes from when it is not [cohort]'s own; none for its own. A
  /// servants cohort's rules are its service's own.
  String? inheritedIn(Translations texts, CoreCohort cohort) =>
      cohort.isServantsCohort || cohortId == cohort.id
      ? null
      : cohortName.isEmpty
      ? texts.notebookRules.groupRuleCard.fromService
      : texts.notebookRules.groupRuleCard.starts(
          start: CoreCohortKind.service.namedIn(texts, cohortName),
        );
}
