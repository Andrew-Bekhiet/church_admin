import 'package:church_admin/church_admin.dart';

extension GroupRuleDraftWords on GroupRuleDraft {
  String get audiencesInWords => [
    for (final audience in audiences) audience.label,
  ].join('، ');

  String get kindAndAudiencesInWords =>
      '${mode.choiceLabel}، $audiencesInWords';

  String get datesInWords {
    final start = switch (startsOn.daysSince(today)) {
      0 => 'من النهارده',
      1 => 'من بكرة',
      _ => 'من ${startsOn.dayInWordsFrom(today)}',
    };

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
    final reaches = switch (this) {
      NewGroupRuleDraft() => 0,
      EditedGroupRuleDraft(:final rule) => rule.reaches,
    };
    if (reaches > 0) {
      final people = reaches.peopleInWords(
        members: members,
        servants: servants,
      );

      return 'هيوصل لـ $people';
    }

    return switch ((members, servants, cohort.kind)) {
      (true, true, _) => 'هيوصل للمخدومين والخدام',
      (false, true, _) => 'هيوصل لكل الخدام',
      (_, _, CoreCohortKind.service) => 'هيوصل للخدمة كلها',
      _ => 'هيوصل للفصل كله',
    };
  }
}
