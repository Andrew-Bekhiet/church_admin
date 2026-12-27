import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/fake_meetings_dao.dart';
import '../../../../fakes/fake_study_years_dao.dart';
import '../../../../fakes/recording_analytics_provider.dart';

void main() {
  const primary = Service(id: 'primary', name: 'خدمة ابتدائي');
  const sundaySchool = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: primary,
    serviceId: 'primary',
  );

  late FakeMeetingsDAO meetings;
  late RecordingAnalyticsProvider analytics;
  late MeetingFormController form;
  late ObjectSaveOutcome<Meeting> outcome;

  setUp(() {
    meetings = FakeMeetingsDAO();
    analytics = RecordingAnalyticsProvider();
  });

  MeetingSaveCubit cubitFor(MeetingEditIntent intent) {
    form = MeetingFormController(
      intent: intent,
      rights: MeetingEditRights.of(
        const User(
          uid: 'user-1',
          name: 'خادم',
          permissions: PermissionsSet.fromSet({
            UserPermission.readAllData,
            UserPermission.recordAllAttendance,
          }),
        ),
      ),
      studyYearsDAO: FakeStudyYearsDAO(),
    );
    addTearDown(form.dispose);

    return MeetingSaveCubit(
      form: form,
      meetings: meetings,
      analyticsService: AnalyticsService([analytics], FakeLoggingService()),
    );
  }

  blocTest<MeetingSaveCubit, ObjectSaveProgress>(
    'a named new meeting is saved in its service',
    build: () => cubitFor(const CreateMeetingInService(service: primary)),
    act: (cubit) async {
      form.name.setValue('اجتماع جديد');
      outcome = await cubit.submit();
    },
    expect: () => const [SavingObject(), NotSavingObject()],
    verify: (_) {
      expect(outcome, isA<ObjectSaved<Meeting>>());
      expect(
        meetings.createdMeetings.single,
        isA<Meeting>()
            .having((m) => m.name, 'name', 'اجتماع جديد')
            .having((m) => m.serviceId, 'serviceId', primary.id),
      );
    },
  );

  blocTest<MeetingSaveCubit, ObjectSaveProgress>(
    'a new meeting without a name is not saved',
    build: () => cubitFor(const CreateMeetingInService(service: primary)),
    act: (cubit) async => outcome = await cubit.submit(),
    verify: (_) {
      expect(outcome, isA<InvalidObject<Meeting>>());
      expect(meetings.createdMeetings, isEmpty);
    },
  );

  blocTest<MeetingSaveCubit, ObjectSaveProgress>(
    'an edited meeting is updated',
    build: () => cubitFor(const UpdateMeeting(meeting: sundaySchool)),
    act: (cubit) async {
      form.name.setValue('اجتماع الجمعة');
      outcome = await cubit.submit();
    },
    verify: (_) => expect(meetings.updatedMeetings, [
      sundaySchool.copyWith(name: 'اجتماع الجمعة'),
    ]),
  );

  blocTest<MeetingSaveCubit, ObjectSaveProgress>(
    'a save that takes away a schedule its editor may not put back reports so',
    build: () => cubitFor(
      UpdateMeeting(
        meeting: sundaySchool.copyWith(
          autoAttendanceWeekday: DateTime.friday,
          autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
          autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
          autoAttendanceRecordsServants: true,
        ),
      ),
    ),
    act: (cubit) {
      form.isAutoAttendanceEnabled.setValue(false);

      return cubit.submit();
    },
    verify: (_) => expect(
      analytics.trackedEventsOf<MeetingSaveAttempt>().single,
      isA<MeetingSaveAttempt>()
          .having((e) => e.savedSchedule, 'savedSchedule', isNotNull)
          .having((e) => e.chosenSchedule, 'chosenSchedule', isNull)
          .having((e) => e.losesAutoAttendanceForGood, 'losesForGood', isTrue),
    ),
  );

  blocTest<MeetingSaveCubit, ObjectSaveProgress>(
    'an update the server applied to nothing is reported as failed',
    setUp: () => meetings.updatesFindNothing = true,
    build: () => cubitFor(const UpdateMeeting(meeting: sundaySchool)),
    act: (cubit) async {
      form.name.setValue('اجتماع الجمعة');
      outcome = await cubit.submit();
    },
    verify: (cubit) {
      expect(
        outcome,
        isA<ObjectSaveFailed<Meeting>>().having(
          (failure) => failure.error,
          'error',
          isA<ObjectUpdateNotSavedException>(),
        ),
      );
      expect(cubit.state, const NotSavingObject());
    },
  );

  blocTest<MeetingSaveCubit, ObjectSaveProgress>(
    'a second save while the first is running saves nothing more',
    setUp: () => meetings.saveGate = Completer(),
    build: () => cubitFor(const CreateMeetingInService(service: primary)),
    act: (cubit) async {
      form.name.setValue('اجتماع جديد');
      final first = cubit.submit();
      outcome = await cubit.submit();
      meetings.saveGate?.complete();
      await first;
    },
    verify: (_) {
      expect(outcome, isA<ObjectSaveAlreadyInProgress<Meeting>>());
      expect(meetings.createdMeetings, hasLength(1));
    },
  );

  blocTest<MeetingSaveCubit, ObjectSaveProgress>(
    'the form cannot be changed while it is being saved',
    build: () => cubitFor(const UpdateMeeting(meeting: sundaySchool)),
    act: (cubit) => fakeAsync((async) {
      meetings.saveGate = Completer();
      form.name.setValue('اجتماع الجمعة');
      unawaited(cubit.submit());
      async.flushMicrotasks();
      form.name.setValue('اجتماع السبت');
      meetings.saveGate?.complete();
      async.flushMicrotasks();
    }),
    verify: (_) {
      expect(meetings.updatedMeetings.single.name, 'اجتماع الجمعة');
      expect(form.name.fieldValue, 'اجتماع الجمعة');
    },
  );

  blocTest<MeetingSaveCubit, ObjectSaveProgress>(
    'the form can be changed again after a failed save',
    setUp: () => meetings.updatesFindNothing = true,
    build: () => cubitFor(const UpdateMeeting(meeting: sundaySchool)),
    act: (cubit) async {
      form.name.setValue('اجتماع الجمعة');
      await cubit.submit();
      form.name.setValue('اجتماع السبت');
    },
    verify: (_) => expect(form.name.fieldValue, 'اجتماع السبت'),
  );

  blocTest<MeetingSaveCubit, ObjectSaveProgress>(
    'a save that finishes after its editor closed leaves the state alone',
    build: () => cubitFor(const CreateMeetingInService(service: primary)),
    act: (cubit) {
      final async = FakeAsync()
        ..run((_) {
          meetings.saveGate = Completer();
          form.name.setValue('اجتماع جديد');
          unawaited(cubit.submit().then((result) => outcome = result));
        })
        ..flushMicrotasks();
      unawaited(cubit.close());
      meetings.saveGate?.complete();
      async.flushMicrotasks();
    },
    expect: () => const [SavingObject()],
    verify: (_) =>
        expect(outcome, isA<ObjectSaveAbandonedBecauseEditorClosed<Meeting>>()),
  );
}
