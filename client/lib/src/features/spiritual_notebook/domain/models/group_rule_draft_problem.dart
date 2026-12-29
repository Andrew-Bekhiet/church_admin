import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_items.dart';

/// Why a class's or service's rule cannot be saved as it is.
enum GroupRuleDraftProblem {
  /// No day has an item.
  noItems('ضيف بند واحد على الأقل'),

  /// A day of «قانون كامل» has items but none of the core ones.
  dayWithoutCoreItem(
    'كل يوم فيه بنود لازم يكون فيه بند واحد على الأقل من القانون الأساسي',
  ),

  /// The last day comes before the first.
  endsBeforeStart('آخر يوم مينفعش يكون قبل أول يوم'),

  versesOutsideDates('فيه آيات في يوم برة أيام القانون');

  final String message;

  /// Whether it is said with the dates rather than with the items.
  bool get isAboutDates => this == endsBeforeStart;

  const GroupRuleDraftProblem(this.message);

  static GroupRuleDraftProblem? firstOf(GroupRuleDraft draft) {
    final weekdays = draft.weekdays;
    if (weekdays.every((day) => day.items.isEmpty)) return noItems;
    if (draft.mode == GroupRuleMode.replace &&
        weekdays.any(
          (day) =>
              day.items.isNotEmpty &&
              !day.items.any(draft.programItems.marksCore),
        )) {
      return dayWithoutCoreItem;
    }
    if (draft.endsOn case final end? when draft.startsOn.daysSince(end) > 0) {
      return endsBeforeStart;
    }
    if (draft.versesOutsideDates != null) return versesOutsideDates;

    return null;
  }
}
