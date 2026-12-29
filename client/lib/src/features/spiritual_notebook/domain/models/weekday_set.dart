import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';

/// Weekdays that go by one name.
enum WeekdaySet {
  everyDay('كل يوم', {
    CoreWeekday.sunday,
    CoreWeekday.monday,
    CoreWeekday.tuesday,
    CoreWeekday.wednesday,
    CoreWeekday.thursday,
    CoreWeekday.friday,
    CoreWeekday.saturday,
  }),
  workWeek('أيام الأسبوع', {
    CoreWeekday.sunday,
    CoreWeekday.monday,
    CoreWeekday.tuesday,
    CoreWeekday.wednesday,
    CoreWeekday.thursday,
  }),
  weekend('الويك إند', {CoreWeekday.friday, CoreWeekday.saturday});

  final String label;
  final Set<CoreWeekday> days;

  const WeekdaySet(this.label, this.days);
}
