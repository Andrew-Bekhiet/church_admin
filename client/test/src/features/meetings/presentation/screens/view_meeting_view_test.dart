import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/meetings/application/meeting_actions_cubit.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_action.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_meeting_details.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_meeting_view.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/archive_meeting_dialog.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_groups_dao.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/fake_meetings_dao.dart';
import '../../../../fakes/fake_services_dao.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';

void main() {
  const physicalSizeShowingWholePage = Size(1080, 4000);
  const devicePixelRatio = 2.0;
  const primary = Service(
    id: 'primary',
    name: 'خدمة ابتدائي',
    defaultMeetingId: 'meeting-1',
  );
  const sundaySchool = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: primary,
  );
  final fridayMeeting = sundaySchool.copyWith(
    id: 'meeting-2',
    name: 'اجتماع الجمعة',
  );
  final archived = fridayMeeting.copyWith(isArchived: true);
  const recorder = {
    UserPermission.readAllData,
    UserPermission.recordAllAttendance,
  };
  const recorderAndServiceEditor = {...recorder, UserPermission.writeAllData};

  final archiveButton = find.byKey(ViewMeetingDetailsKeys.archiveButton);
  final restoreButton = find.byKey(ViewMeetingDetailsKeys.restoreButton);
  final setDefaultButton = find.byKey(ViewMeetingDetailsKeys.setDefaultButton);
  final undoButton = find.byKey(ViewMeetingViewKeys.undoButton);

  late FakeMeetingsDAO meetings;
  late FakeServicesDAO services;
  late FakeLoggingService logging;
  late RecordingAnalyticsProvider analytics;

  setUp(() {
    meetings = FakeMeetingsDAO();
    services = FakeServicesDAO();
    logging = FakeLoggingService();
    analytics = RecordingAnalyticsProvider();
  });
  tearDown(defaultTearDown);

  Future<void> pumpMeetingViewWithPermissions(
    WidgetTester tester,
    Meeting meeting, {
    required Set<UserPermission> permissions,
  }) async {
    tester.view
      ..physicalSize = physicalSizeShowingWholePage
      ..devicePixelRatio = devicePixelRatio;
    addTearDown(tester.view.reset);
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      User(
        uid: 'user-1',
        name: 'خادم',
        permissions: PermissionsSet.fromSet(permissions),
      ),
    );
    final analyticsService = AnalyticsService([analytics], logging);
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      loggingServiceProvider.overrideWithValue(logging),
      analyticsServiceProvider.overrideWithValue(analyticsService),
    ]);
    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp(
            scaffoldMessengerKey: scaffoldMessengerKey,
            home: BlocProvider(
              create: (_) => MeetingActionsCubit(
                meetings: meetings,
                services: services,
                groups: FakeGroupsDAO(),
                analyticsService: analyticsService,
              ),
              child: Scaffold(body: ViewMeetingView(meeting: meeting)),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder button) async {
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> archiveAndConfirm(WidgetTester tester) async {
    await tapAndSettle(tester, archiveButton);
    await tapAndSettle(
      tester,
      find.byKey(ConfirmationDialogKeys.confirmButton),
    );
  }

  testWidgets('a viewer who may not edit the meeting is offered no action', (
    tester,
  ) async {
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting,
      permissions: const {},
    );

    expect(find.byKey(ViewMeetingDetailsKeys.name), findsOneWidget);
    expect(archiveButton, findsNothing);
    expect(setDefaultButton, findsNothing);
  });

  testWidgets('someone who only records attendance may archive the meeting '
      'but not choose the default', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting,
      permissions: recorder,
    );

    expect(archiveButton, findsOneWidget);
    expect(setDefaultButton, findsNothing);
  });

  testWidgets('the default meeting is not offered to become the default', (
    tester,
  ) async {
    await pumpMeetingViewWithPermissions(
      tester,
      sundaySchool,
      permissions: recorderAndServiceEditor,
    );

    expect(archiveButton, findsOneWidget);
    expect(setDefaultButton, findsNothing);
  });

  testWidgets('an archived meeting can only be restored', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      archived,
      permissions: recorderAndServiceEditor,
    );

    expect(restoreButton, findsOneWidget);
    expect(archiveButton, findsNothing);
    expect(setDefaultButton, findsNothing);
  });

  testWidgets('a meeting is archived only once confirmed', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting,
      permissions: recorder,
    );

    await tapAndSettle(tester, archiveButton);
    await tapAndSettle(tester, find.byKey(ConfirmationDialogKeys.cancelButton));
    expect(meetings.isArchivedByMeetingId, isEmpty);

    await archiveAndConfirm(tester);
    expect(meetings.isArchivedByMeetingId, {fridayMeeting.id: true});
  });

  for (final (meeting, warns, matcher) in [
    (sundaySchool, 'warns that no default is left', findsOneWidget),
    (fridayMeeting, 'has no such warning', findsNothing),
  ]) {
    testWidgets('archiving ${meeting.name} $warns', (tester) async {
      await pumpMeetingViewWithPermissions(
        tester,
        meeting,
        permissions: recorder,
      );

      await tapAndSettle(tester, archiveButton);

      expect(find.byKey(ArchiveMeetingDialogKeys.losesDefaultWarning), matcher);
    });
  }

  testWidgets('an undo is offered for ten seconds', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting,
      permissions: recorder,
    );
    await archiveAndConfirm(tester);

    await tester.pump(const Duration(seconds: 9));
    expect(undoButton, findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byKey(ViewMeetingViewKeys.doneMessage), findsNothing);
    expect(undoButton, findsNothing);
  });

  testWidgets('undoing an archive restores the meeting', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting,
      permissions: recorder,
    );
    await archiveAndConfirm(tester);

    await tapAndSettle(tester, undoButton);

    expect(meetings.isArchivedByMeetingId, {fridayMeeting.id: false});
    expect(services.defaultMeetingIdByServiceId, isEmpty);
  });

  testWidgets('an undo tapped while another action runs says it did not '
      'happen', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting,
      permissions: recorderAndServiceEditor,
    );
    await archiveAndConfirm(tester);
    services.saveGate = Completer();
    await tester.tap(setDefaultButton);
    await tester.pump();

    await tester.tap(undoButton);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byKey(ViewMeetingViewKeys.undoFailedMessage), findsOneWidget);
    services.saveGate?.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('undoing the archive of the default meeting makes it the '
      'default again', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      sundaySchool,
      permissions: recorderAndServiceEditor,
    );
    await archiveAndConfirm(tester);

    await tapAndSettle(tester, undoButton);

    expect(meetings.isArchivedByMeetingId, {sundaySchool.id: false});
    expect(services.defaultMeetingIdByServiceId, {
      primary.id: sundaySchool.id,
    });
  });

  testWidgets('an undo that restores the meeting but not its default says it '
      'failed', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      sundaySchool,
      permissions: recorderAndServiceEditor,
    );
    await archiveAndConfirm(tester);
    services.defaultMeetingError = Exception('no connection');

    await tapAndSettle(tester, undoButton);

    expect(meetings.isArchivedByMeetingId, {sundaySchool.id: false});
    expect(find.byKey(ViewMeetingViewKeys.undoFailedMessage), findsOneWidget);
  });

  testWidgets('archiving the default meeting cannot be undone by someone who '
      'may not choose the default', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      sundaySchool,
      permissions: recorder,
    );

    await archiveAndConfirm(tester);

    expect(find.byKey(ViewMeetingViewKeys.doneMessage), findsOneWidget);
    expect(undoButton, findsNothing);
  });

  testWidgets('a new default can be undone back to the previous one', (
    tester,
  ) async {
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting,
      permissions: recorderAndServiceEditor,
    );

    await tapAndSettle(tester, setDefaultButton);
    expect(services.defaultMeetingIdByServiceId, {
      primary.id: fridayMeeting.id,
    });

    await tapAndSettle(tester, undoButton);
    expect(services.defaultMeetingIdByServiceId, {
      primary.id: sundaySchool.id,
    });
  });

  testWidgets('a first default has nothing to undo to', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting.copyWith(service: primary.copyWith(defaultMeetingId: null)),
      permissions: recorderAndServiceEditor,
    );

    await tapAndSettle(tester, setDefaultButton);

    expect(find.byKey(ViewMeetingViewKeys.doneMessage), findsOneWidget);
    expect(undoButton, findsNothing);
  });

  testWidgets('a failed archive is explained, shows no success and is reported '
      'without details', (tester) async {
    meetings.updatesFindNothing = true;
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting,
      permissions: recorder,
    );

    await archiveAndConfirm(tester);

    expect(find.byKey(CAErrorDialogKeys.dismissButton), findsOneWidget);
    expect(find.byKey(ViewMeetingViewKeys.doneMessage), findsNothing);
    expect(logging.reportedErrors.single.data, {
      'objectType': 'Meeting',
      'objectId': fridayMeeting.id,
    });
  });

  testWidgets('deciding against an archive is reported', (tester) async {
    await pumpMeetingViewWithPermissions(
      tester,
      fridayMeeting,
      permissions: recorder,
    );

    await tapAndSettle(tester, archiveButton);
    await tapAndSettle(tester, find.byKey(ConfirmationDialogKeys.cancelButton));

    expect(analytics.trackedEvents.single, isA<MeetingArchiveDecline>());
  });

  for (final (action, meeting, button, undoneBy) in [
    ('an archive', fridayMeeting, archiveButton, MeetingAction.restore),
    ('a restore', archived, restoreButton, MeetingAction.archive),
    (
      'a new default',
      fridayMeeting,
      setDefaultButton,
      MeetingAction.returnDefault,
    ),
  ]) {
    testWidgets('undoing $action is reported as an undo, unlike the action', (
      tester,
    ) async {
      await pumpMeetingViewWithPermissions(
        tester,
        meeting,
        permissions: recorderAndServiceEditor,
      );
      if (button == archiveButton) {
        await archiveAndConfirm(tester);
      } else {
        await tapAndSettle(tester, button);
      }

      await tapAndSettle(tester, undoButton);

      final [done, undone] = analytics
          .trackedEventsOf<MeetingActionAttempt>()
          .toList();
      expect((done.isUndo, undone.isUndo), (false, true));
      expect(undone.action, undoneBy);
    });
  }
}
