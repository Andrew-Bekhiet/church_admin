import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';

extension DaysAgoInCairo on DateTime {
  int get daysAgoInCairo => CairoDay.today().daysSince(
    CairoDay(year: year, month: month, day: day),
  );
}
