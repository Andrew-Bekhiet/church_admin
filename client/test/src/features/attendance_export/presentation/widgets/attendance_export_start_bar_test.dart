import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_forecast.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_start_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';

void main() {
  group('the bar above the export button says', () {
    setUpAll(() => initializeDateFormatting('ar'));

    final wordsByForecast = <AttendanceExportForecast, (String, String?)>{
      const AttendanceExportCounted(
        heldDaysCount: 4,
        rosterPersonsCount: 25,
        rosterServantsCount: 6,
      ): (
        '٤ أيام اجتماع، ٢٥ مخدومًا، ٦ خدام',
        null,
      ),
      const AttendanceExportCounted(
        heldDaysCount: 4,
        rosterPersonsCount: 25,
        hasUncountedServants: true,
      ): (
        '٤ أيام اجتماع، ٢٥ مخدومًا، والخدام',
        null,
      ),
      const AttendanceExportCounted(
        heldDaysCount: 4,
        rosterPersonsCount: 0,
        hasOnlyFormerPersons: true,
      ): (
        '٤ أيام اجتماع، مخدومين ليسوا في الكشف الآن',
        null,
      ),
      const AttendanceExportPeriodTooLong(): (
        'الفترة أطول من سنة',
        'اختر فترة لا تزيد عن سنة للمتابعة',
      ),
      const AttendanceExportWithoutDays(): (
        'لا يوجد حضور مسجل في هذه الفترة',
        'اختر فترة أخرى للمتابعة',
      ),
      const AttendanceExportWithoutPeople(isFiltered: true): (
        'لا يوجد أحد بهذه الاختيارات',
        'غيّر السنة الدراسية أو النوع للمتابعة',
      ),
      const AttendanceExportWithoutPeople(isFiltered: false): (
        'لا يوجد أحد بهذه الاختيارات',
        null,
      ),
    };

    for (final MapEntry(key: forecast, value: (title, hint))
        in wordsByForecast.entries) {
      testWidgets('«$title»${hint == null ? '' : ' and how to go on'}', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialUiTestApp.withThemeAndLocale(
            child: AttendanceExportStartBar(forecast: forecast, onStart: () {}),
          ),
        );

        String? textAt(Key key) =>
            tester.widgetList<Text>(find.byKey(key)).firstOrNull?.data;
        expect(textAt(AttendanceExportStartBarKeys.title), title);
        expect(textAt(AttendanceExportStartBarKeys.hint), hint);
      });
    }
  });
}
