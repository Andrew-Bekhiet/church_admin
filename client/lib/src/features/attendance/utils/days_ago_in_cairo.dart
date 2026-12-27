import 'package:church_admin/church_admin.dart';

extension DaysAgoInCairo on DateTime {
  int get daysAgoInCairo => CairoDay.today().daysSince(
    CairoDay(year: year, month: month, day: day),
  );
}
