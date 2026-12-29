import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final Translations(
    :attendance,
    :auth,
    :dataAnalysis,
    :dataChecks,
    :places,
    :advancedSearch,
  ) = AppLocale.arEg
      .buildSync();

  for (final (text, expected) in [
    (attendance.overflowMenu.days(days: 30), '٣٠ يوم'),
    (attendance.trackRecord.absence(count: 12), 'غياب ١٢ مرة'),
    (attendance.trackRecord.daysAgo(days: 3), 'منذ ٣ يوم'),
    (attendance.trackRecord.weeksAgo(weeks: 2), 'منذ ٢ أسبوع'),
    (
      auth.newPassword.minLength(count: 8),
      'تتكون من على الأقل ٨ حروف',
    ),
    (
      dataAnalysis.meetingsFilter.chip(selected: 1, total: 12),
      'الاجتماعات (١/١٢)',
    ),
    (
      dataAnalysis.attendanceCard.attended(attended: 9, held: 10),
      'حضر ٩ من ١٠ يوم',
    ),
    (dataAnalysis.singleDayKpis.outOf(count: 1000), 'من أصل ١٠٠٠'),
    (
      dataChecks.completeness.incomplete(percent: 75),
      'اكتمال البيانات: ٧٥٪',
    ),
    (
      dataChecks.reportHeader.passedSummary(passed: 0, total: 6),
      'اجتاز ٠ من ٦ فحوصات',
    ),
    (places.addressText.storey(number: 2), 'الدور ٢'),
    (places.addressText.apartment(number: 15), 'شقة ١٥'),
    (
      advancedSearch.operator.withinDistance(meters: 30),
      'على بعد ٣٠ متر من',
    ),
    (
      advancedSearch.operator.withinDistance(meters: 12.5),
      'على بعد ١٢٫٥ متر من',
    ),
  ]) {
    test('«$expected» is written in Arabic digits', () {
      expect(text, expected);
    });
  }
}
