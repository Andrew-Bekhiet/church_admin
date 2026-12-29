import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';

extension PeopleCountedWords on int {
  /// This many people with the noun of [audiences].
  String peopleInWords(List<GroupAudience> audiences) {
    final people = t.notebookRules.people;

    return switch ((
      audiences.contains(GroupAudience.members),
      audiences.contains(GroupAudience.servants),
    )) {
      (true, true) => people.everyone(count: this),
      (false, true) => people.servants(count: this),
      _ => people.members(count: this),
    };
  }
}
