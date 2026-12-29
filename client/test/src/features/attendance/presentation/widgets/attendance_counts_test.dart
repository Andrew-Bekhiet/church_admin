import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_group_header.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_summary_segment.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';

void main() {
  testWidgets("a group's counts are in Arabic digits", (tester) async {
    await tester.pumpWidget(
      const MaterialUiTestApp(
        child: AttendanceGroupHeader(
          groupName: 'أولى ابتدائي',
          presentCount: 12,
          absentCount: 3,
          totalCount: 15,
        ),
      ),
    );

    expect(
      tester.textIn(find.byKey(AttendanceGroupHeaderKeys.counts)),
      '١٢ حاضر | ٣ غائب | ١٥ الكل',
    );
  });

  testWidgets("the roster's counts are in Arabic digits", (tester) async {
    await tester.pumpWidget(
      MaterialUiTestApp(
        child: AttendanceSummarySegment(
          label: 'حاضر',
          count: 120,
          selected: true,
          onTap: () {},
        ),
      ),
    );

    expect(
      tester.textIn(find.byKey(AttendanceSummarySegmentKeys.countAndLabel)),
      '١٢٠ حاضر',
    );
  });
}
