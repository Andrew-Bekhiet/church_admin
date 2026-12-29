import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:church_admin/src/features/meetings/application/meeting_actions_cubit.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_action.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_groups_dao.dart';
import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/fake_meetings_dao.dart';
import '../../../fakes/fake_services_dao.dart';
import '../../../fakes/recording_analytics_provider.dart';

void main() {
  const primary = Service(id: 'primary', name: 'خدمة ابتدائي');
  const choir = Group(id: 'choir', name: 'كورال');
  const sundaySchool = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: primary,
  );
  const rehearsal = Meeting(
    id: 'meeting-2',
    name: 'تدريب الكورال',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    group: choir,
  );
  final archived = sundaySchool.copyWith(isArchived: true);

  late FakeMeetingsDAO meetings;
  late FakeServicesDAO services;
  late FakeGroupsDAO groups;
  late RecordingAnalyticsProvider analytics;

  setUp(() {
    meetings = FakeMeetingsDAO();
    services = FakeServicesDAO();
    groups = FakeGroupsDAO();
    analytics = RecordingAnalyticsProvider();
  });

  MeetingActionsCubit cubit() => MeetingActionsCubit(
    meetings: meetings,
    services: services,
    groups: groups,
    analyticsService: AnalyticsService([analytics], FakeLoggingService()),
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    'archiving a meeting saves it as archived',
    build: cubit,
    act: (cubit) => cubit.tryArchive(sundaySchool),
    expect: () => [MeetingAction.archive, null],
    verify: (_) => expect(meetings.isArchivedByMeetingId, {
      sundaySchool.id: true,
    }),
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    'restoring a meeting does not make it the default',
    build: cubit,
    act: (cubit) => cubit.tryRestore(archived),
    verify: (_) {
      expect(meetings.isArchivedByMeetingId, {sundaySchool.id: false});
      expect(services.defaultMeetingIdByServiceId, isEmpty);
    },
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    'undoing the archiving of a default meeting makes it the default again',
    build: cubit,
    act: (cubit) => cubit.tryRestore(archived, asDefault: true),
    verify: (_) {
      expect(meetings.isArchivedByMeetingId, {sundaySchool.id: false});
      expect(services.defaultMeetingIdByServiceId, {
        primary.id: sundaySchool.id,
      });
    },
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    "a service's meeting becomes the default of its service",
    build: cubit,
    act: (cubit) => cubit.trySetDefault(sundaySchool),
    expect: () => [MeetingAction.setDefault, null],
    verify: (_) => expect(services.defaultMeetingIdByServiceId, {
      primary.id: sundaySchool.id,
    }),
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    "a group's meeting becomes the default of its group",
    build: cubit,
    act: (cubit) => cubit.trySetDefault(rehearsal),
    verify: (_) =>
        expect(groups.defaultMeetingIdByGroupId, {choir.id: rehearsal.id}),
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    'undoing a new default brings the previous one back',
    build: cubit,
    act: (cubit) => cubit.tryReturnDefaultTo('meeting-3', sundaySchool),
    verify: (_) {
      expect(services.defaultMeetingIdByServiceId, {primary.id: 'meeting-3'});
      expect(
        analytics.trackedEventsOf<MeetingActionAttempt>().single.action,
        MeetingAction.returnDefault,
      );
    },
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    'a change the server applied to nothing fails, and another can be tried',
    setUp: () => meetings.updatesFindNothing = true,
    build: cubit,
    act: (cubit) async {
      await expectLater(
        cubit.tryArchive(sundaySchool),
        throwsA(isA<ObjectUpdateNotSavedException>()),
      );
      meetings.updatesFindNothing = false;
      expect(await cubit.tryArchive(sundaySchool), isTrue);
    },
    expect: () => [MeetingAction.archive, null, MeetingAction.archive, null],
    verify: (_) {
      expect(meetings.isArchivedByMeetingId, {sundaySchool.id: true});
      expect(
        analytics.trackedEventsOf<MeetingActionAttempt>().map(
          (event) => event.isSuccess,
        ),
        [false, true],
      );
    },
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    'a second action while one is running does nothing',
    setUp: () => meetings.saveGate = Completer(),
    build: cubit,
    act: (cubit) async {
      final archiving = cubit.tryArchive(sundaySchool);
      expect(await cubit.trySetDefault(sundaySchool), isFalse);
      meetings.saveGate?.complete();
      await archiving;
    },
    verify: (_) => expect(services.defaultMeetingIdByServiceId, isEmpty),
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    'an undo still works when its page closed while the action ran',
    setUp: () => meetings.saveGate = Completer(),
    build: cubit,
    act: (cubit) async {
      final archiving = cubit.tryArchive(sundaySchool);
      await cubit.close();
      meetings.saveGate?.complete();
      await archiving;

      expect(await cubit.tryRestore(archived), isTrue);
    },
    verify: (_) =>
        expect(meetings.isArchivedByMeetingId, {sundaySchool.id: false}),
  );

  blocTest<MeetingActionsCubit, MeetingAction?>(
    'an undo still works after its page closed',
    build: cubit,
    act: (cubit) async {
      await cubit.close();
      await cubit.tryRestore(archived);
    },
    verify: (_) =>
        expect(meetings.isArchivedByMeetingId, {sundaySchool.id: false}),
  );
}
