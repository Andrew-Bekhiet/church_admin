import 'package:church_admin/church_admin.dart';
// table_calendar's month arrows need the framework's own Material above them
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as framework show Material;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final firstFriday = DateTime(2026, 7, 3);
  final secondFriday = DateTime(2026, 7, 10);
  final thirdFriday = DateTime(2026, 7, 17);
  final fourthFriday = DateTime(2026, 7, 24);

  setUpAll(() => initializeDateFormatting('ar'));

  String inArabic(DateTime day) => DateFormat('yyyy/M/d', 'ar').format(day);

  Future<Map<String, ({String value, String? caption})>> pumpFiguresOf(
    WidgetTester tester, {
    required Set<DateTime> attendedDays,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: framework.Material(
          child: SingleChildScrollView(
            child: PersonMeetingAttendanceCard(
              personId: 'person',
              range: DateTimeRange(start: firstFriday, end: fourthFriday),
              analysis: PersonMeetingAttendanceAnalysis(
                personId: 'person',
                meeting: const Meeting(
                  id: 'meeting',
                  name: 'مدارس الأحد',
                  audience: MeetingAudience.onlyPersons,
                  isArchived: false,
                ),
                asServant: false,
                heldDays: [
                  firstFriday,
                  secondFriday,
                  thirdFriday,
                  fourthFriday,
                ],
                attendedDays: attendedDays,
              ),
            ),
          ),
        ),
      ),
    );

    return {
      for (final tile in tester.widgetList<AttendanceKpiTile>(
        find.byType(AttendanceKpiTile),
      ))
        tile.label: (value: tile.value, caption: tile.caption),
    };
  }

  testWidgets(
    'a person who missed the latest meetings sees since when',
    (tester) async {
      final figures = await pumpFiguresOf(
        tester,
        attendedDays: {firstFriday, secondFriday},
      );

      expect(figures['نسبة الحضور']?.value, '50%');
      expect(figures['غياب متواصل'], (
        value: '2',
        caption: 'منذ ${inArabic(thirdFriday)}',
      ));
      expect(figures, isNot(contains('المواظبة الحالية')));
    },
  );

  testWidgets(
    'a person who came to the latest meetings sees their current run',
    (tester) async {
      final figures = await pumpFiguresOf(
        tester,
        attendedDays: {firstFriday, thirdFriday, fourthFriday},
      );

      expect(figures['نسبة الحضور']?.value, '75%');
      expect(figures['المواظبة الحالية'], (
        value: '2',
        caption: 'من ${inArabic(thirdFriday)} إلى ${inArabic(fourthFriday)}',
      ));
      expect(figures, isNot(contains('غياب متواصل')));
    },
  );
}
