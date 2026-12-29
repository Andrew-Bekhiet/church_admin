import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_audiences_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/verses_outside_dates_in_words.dart';

extension GroupRuleDraftWords on GroupRuleDraft {
  String get kindAndAudiencesInWords =>
      t.notebookRules.groupRuleDraft.kindAndAudiences(
        kind: t.notebookRules.groupRuleEditor.modeChoice(mode: mode),
        audiences: '${audiences.inWords}',
      );

  String problemInWords(GroupRuleDraftProblem problem) => switch (problem) {
    GroupRuleDraftProblem.versesOutsideDates =>
      versesOutsideDates?.inWordsFrom(
            today,
            isNewRule: this is NewGroupRuleDraft,
          ) ??
          t.notebookRules.groupRuleEditor.problem(problem: problem),
    _ => t.notebookRules.groupRuleEditor.problem(problem: problem),
  };

  String get datesInWords {
    final start = t.notebookRules.groupRuleDraft.startsOn(
      start: startsOn.inWordsFrom(today),
    );

    return switch (endsOn) {
      final end? => t.notebookRules.groupRuleDraft.until(
        start: start,
        end: end.dayInWordsFrom(today),
      ),
      null => t.notebookRules.groupRuleDraft.openEnded(start: start),
    };
  }

  /// A new rule, or one that reaches nobody today, names the cohort as a
  /// whole, as the Core has no count for it.
  String reachInWords(CoreCohort cohort) {
    final servants = audiences.contains(GroupAudience.servants);
    final members = audiences.contains(GroupAudience.members);
    if (reaches case final count? when count > 0) {
      return switch ((members, servants)) {
        (true, true) => t.notebookRules.reach.everyone(count: count),
        (false, true) => t.notebookRules.reach.servants(count: count),
        _ => t.notebookRules.reach.members(count: count),
      };
    }

    return switch ((members, servants, cohort.kind)) {
      (true, true, _) => t.notebookRules.reach.allMembersAndServants,
      (false, true, _) => t.notebookRules.reach.allServants,
      (_, _, CoreCohortKind.service) => t.notebookRules.reach.wholeService,
      _ => t.notebookRules.reach.wholeClass,
    };
  }
}
