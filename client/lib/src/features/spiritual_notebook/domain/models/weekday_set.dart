/// Weekdays that go by one name. Weekday 0 is Sunday.
enum WeekdaySet {
  everyDay('كل يوم', {0, 1, 2, 3, 4, 5, 6}),
  workWeek('أيام الأسبوع', {0, 1, 2, 3, 4}),
  weekend('الويك إند', {5, 6});

  final String label;
  final Set<int> days;

  const WeekdaySet(this.label, this.days);
}
