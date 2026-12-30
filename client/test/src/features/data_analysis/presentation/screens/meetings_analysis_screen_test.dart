import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/classes_dao.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/presentation/screens/meetings_analysis_screen.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_range_selector_tile.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';
import '../../../attendance_export/support/attendance_export_fixture.dart';

class _MockClassesDAO extends Mock implements ClassesDAO {}

void main() {
  const meeting = Meeting(
    id: 'meeting',
    name: 'اجتماع',
    audience: MeetingAudience.onlyServants,
    isArchived: false,
  );
  final october = AttendanceExportFixture.daysOfOctober(1, 31);
  final exportButton = find.byKey(MeetingsAnalysisScreenKeys.export);
  late KaiselRouter<AppRoute> router;

  setUpAll(() => initializeDateFormatting('ar'));

  tearDown(defaultTearDown);

  Future<void> openAnalysisOf(
    WidgetTester tester,
    MeetingsAnalysisSubject subject, {
    required Set<UserPermission> permissions,
  }) async {
    final fixture = AttendanceExportFixture(
      user: AttendanceExportFixture.userWith(permissions: permissions),
    );
    when(() => fixture.database.classes).thenReturn(_MockClassesDAO());
    initGlobalProviderContainer(fixture.overrides);
    router = KaiselRouter<AppRoute>(initial: const HomeScreenRoute());

    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp(
            home: RouterScope<AppRoute>(
              router: router,
              child: MeetingsAnalysisScreen(
                title: 'تحليل',
                subject: subject,
                initialRangePreset: october,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("opens the export of the meeting's people over the period on "
      'the screen', (tester) async {
    await openAnalysisOf(
      tester,
      const MeetingAnalysisSubject(meeting),
      permissions: {UserPermission.exportAllAttendance},
    );

    final pastMonth = PastMonthDateTimeRangePreset();
    await tester.tap(find.byKey(AttendanceRangeSelectorTileKeys.period));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(AttendanceRangeSelectorTileKeys.optionFor(pastMonth)).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(exportButton);

    expect(
      router.stack.last,
      AttendanceExportRoute(
        meeting: meeting,
        initialOptions: AttendanceExportOptions(
          period: pastMonth,
          audience: meeting.audience,
        ),
      ),
    );
  });

  final withoutExport = <String, (MeetingsAnalysisSubject, UserPermission)>{
    'a servant without the permission': (
      const MeetingAnalysisSubject(meeting),
      UserPermission.exportAllData,
    ),
    'the analysis of a whole service': (
      const ServiceAnalysisSubject(AttendanceExportFixture.service),
      UserPermission.exportAllAttendance,
    ),
  };
  for (final MapEntry(key: name, value: (subject, permission))
      in withoutExport.entries) {
    testWidgets('offers no export to $name', (tester) async {
      await openAnalysisOf(tester, subject, permissions: {permission});

      expect(exportButton, findsNothing);
    });
  }
}
