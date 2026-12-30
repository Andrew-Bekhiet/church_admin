import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_section.dart';
import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/attendance_grouped_roster.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/record_attendance_fixture.dart';

void main() {
  late RecordAttendanceFixture f;

  setUpAll(() {
    registerFallbackValue(RecordAttendanceFixture.makeMeeting());
    registerFallbackValue(
      MeetingAnalysisSubject(RecordAttendanceFixture.makeMeeting()),
    );
    registerFallbackValue(
      DateTimeRange(start: DateTime(2026), end: DateTime(2026)),
    );
  });

  setUp(() {
    f = RecordAttendanceFixture();
    addTearDown(f.dispose);
  });

  tearDown(defaultTearDown);

  testWidgets('collapsing a section, then opening it again, reports which '
      'section it is', (tester) async {
    const servantsOfWholeService = AttendanceRosterSection(
      ofServants: true,
      studyYear: null,
      entries: [],
    );
    final servantsOfThirdPrimary = AttendanceRosterSection(
      ofServants: true,
      studyYear: StudyYear(order: 3, name: 'ثالثة ابتدائي'),
      entries: const [],
    );
    final cubit = f.createCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: CustomScrollView(
                slivers: [
                  AttendanceGroupedRoster(
                    sections: [servantsOfWholeService, servantsOfThirdPrimary],
                    wholeScope: WholeScope.service,
                    isSearching: false,
                    onToggle: (_) {},
                    onChangeAttendanceTime: (_, _) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final header = find.byKey(
      AttendanceGroupedRosterKeys.headerFor(servantsOfThirdPrimary.key),
    );

    await tester.tap(header);
    await tester.pump();
    await tester.tap(header);
    await tester.pump();

    expect(
      [
        for (final event
            in f.analytics.trackedEventsOf<AttendanceSectionToggle>())
          (event.section, isCollapsed: event.isCollapsed),
      ],
      [
        (servantsOfThirdPrimary, isCollapsed: true),
        (servantsOfThirdPrimary, isCollapsed: false),
      ],
    );
  });
}
