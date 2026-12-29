import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';

/// Weekdays that go by one name.
enum WeekdaySet {
  everyDay({
    CoreWeekday.sunday,
    CoreWeekday.monday,
    CoreWeekday.tuesday,
    CoreWeekday.wednesday,
    CoreWeekday.thursday,
    CoreWeekday.friday,
    CoreWeekday.saturday,
  }),
  workWeek({
    CoreWeekday.sunday,
    CoreWeekday.monday,
    CoreWeekday.tuesday,
    CoreWeekday.wednesday,
    CoreWeekday.thursday,
  }),
  weekend({CoreWeekday.friday, CoreWeekday.saturday});

  final Set<CoreWeekday> days;

  String get label => t.notebook.weekdays(weekdays: this);

  const WeekdaySet(this.days);
}
