import 'package:church_admin/church_admin.dart';

extension GroupRuleDraftWords on GroupRuleDraft {
  String get kindAndAudiencesInWords =>
      '${mode.choiceLabel}، ${audiences.inWords}';

  String problemInWords(GroupRuleDraftProblem problem) => switch (problem) {
    GroupRuleDraftProblem.versesOutsideDates =>
      versesOutsideDates?.inWordsFrom(
            today,
            isNewRule: this is NewGroupRuleDraft,
          ) ??
          problem.message,
    _ => problem.message,
  };

  String get datesInWords {
    final start = 'من ${startsOn.inWordsFrom(today)}';

    return switch (endsOn) {
      final end? => '$start لحد ${end.dayInWordsFrom(today)}',
      null => '$start، مفتوح',
    };
  }

  /// A new rule, or one that reaches nobody today, names the cohort as a
  /// whole, as the Core has no count for it.
  String reachInWords(CoreCohort cohort) {
    final servants = audiences.contains(GroupAudience.servants);
    final members = audiences.contains(GroupAudience.members);
    if (reaches case final count? when count > 0) {
      return 'هيوصل لـ ${count.peopleInWords(audiences)}';
    }

    return switch ((members, servants, cohort.kind)) {
      (true, true, _) => 'هيوصل للمخدومين والخدام',
      (false, true, _) => 'هيوصل لكل الخدام',
      (_, _, CoreCohortKind.service) => 'هيوصل للخدمة كلها',
      _ => 'هيوصل للفصل كله',
    };
  }
}
