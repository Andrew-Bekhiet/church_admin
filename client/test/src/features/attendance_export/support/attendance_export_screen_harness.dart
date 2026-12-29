import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/attendance_export_request.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_screen.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_start_bar.dart';
import 'package:church_admin/src/features/data_export/domain/models/data_export_file.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_file_platform_interface/open_file_platform_interface.dart';

import '../../../material_ui_test_app.dart';
import 'attendance_export_fixture.dart';

class AttendanceExportScreenHarness {
  static const downloadUrl = 'https://example.com/attendance.xlsx';
  static const meetingOfEveryone = Meeting(
    id: 'meeting',
    name: 'اجتماع',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: AttendanceExportFixture.service,
    serviceId: 'service',
  );
  static final heldDay = AttendanceExportFixture.october(9);
  static final allOfOctober = AttendanceExportOptions(
    period: AttendanceExportFixture.daysOfOctober(1, 31),
    audience: MeetingAudience.personsAndServants,
  );
  static final savedFile = DataExportFile(
    path: '/exports/attendance.xlsx',
    lastModified: DateTime(2026),
  );
  static final startButton = find.byKey(AttendanceExportStartBarKeys.start);

  static Future<void> setUpAll() async {
    await initializeDateFormatting('ar');
    registerFallbackValue(allOfOctober.createRequestFor(meetingOfEveryone));
  }

  final fileOpener = RecordingFileOpener();
  final fixture =
      AttendanceExportFixture(
          user: AttendanceExportFixture.userWith(
            permissions: {UserPermission.exportAllAttendance},
          ),
        )
        ..heldDays = {heldDay}
        ..roster = [
          AttendanceExportFixture.createPersonRosterEntry(
            'mina',
            studyYear: AttendanceExportFixture.fourthYear,
          ),
          AttendanceExportFixture.createPersonRosterEntry(
            'marina',
            studyYear: AttendanceExportFixture.fifthYear,
          ),
          AttendanceExportFixture.createServantRosterEntry('kyrillos'),
        ];

  void install() {
    initGlobalProviderContainer(fixture.overrides);
    when(
      () => fixture.exportOperationsStorage.saveFile(
        downloadUrl: downloadUrl,
        deletionsCountBeforeRequest: any(
          named: 'deletionsCountBeforeRequest',
        ),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenAnswer((_) async => savedFile);
    final originalFileOpener = OpenFilePlatform.platform;
    OpenFilePlatform.platform = fileOpener;
    addTearDown(() => OpenFilePlatform.platform = originalFileOpener);
  }

  Future<void> open(
    WidgetTester tester, {
    Meeting meeting = meetingOfEveryone,
    AttendanceExportOptions? options,
  }) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: AttendanceExportScreen(
          meeting: meeting,
          initialOptions: options ?? allOfOctober,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void stubExport(Future<String> Function() answer) => when(
    () => fixture.functionsService.exportAttendance(any()),
  ).thenAnswer((_) => answer());

  void stubFailedExport() => stubExport(
    () async =>
        throw FirebaseFunctionsException(code: 'unavailable', message: ''),
  );

  AttendanceExportRequest verifyAndCaptureExportRequest() =>
      verify(
            () => fixture.functionsService.exportAttendance(captureAny()),
          ).captured.single
          as AttendanceExportRequest;

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  bool canStart(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(startButton).enabled;
}

class RecordingFileOpener extends OpenFilePlatform {
  final openedPaths = <String?>[];
  Future<OpenResult> Function() answer = () async => OpenResult();

  @override
  Future<OpenResult> open(
    String? filePath, {
    String? type,
    bool isIOSAppOpen = false,
    String linuxDesktopName = 'xdg',
    bool linuxUseGio = false,
    bool linuxByProcess = false,
  }) {
    openedPaths.add(filePath);

    return answer();
  }
}
