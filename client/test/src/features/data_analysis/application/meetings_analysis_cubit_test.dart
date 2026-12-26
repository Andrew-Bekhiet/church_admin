import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';

class _MockMeetingsDAO extends Mock implements MeetingsDAO {}

class _MockClassesDAO extends Mock implements ClassesDAO {}

void main() {
  group('MeetingsAnalysisCubit', () {
    late _MockMeetingsDAO dao;
    late _MockClassesDAO classesDao;
    late RecordingAnalyticsProvider analytics;

    final singleDay = DateTimeRange(
      start: DateTime(2026, 7, 12),
      end: DateTime(2026, 7, 12),
    );
    final range = DateTimeRange(
      start: DateTime(2026, 6),
      end: DateTime(2026, 7),
    );

    const service = Service(id: 's1', name: 'خدمة');
    const serviceSubject = ServiceAnalysisSubject(service);

    const class$ = Class(id: 'c1', name: 'فصل');
    const group = Group(id: 'g1', name: 'مجموعة');

    final analysis = MeetingsAttendanceAnalysis(
      title: 'خدمة',
      meetings: const [],
    );
    final reloadedAnalysis = MeetingsAttendanceAnalysis(
      title: 'خدمة محدثة',
      meetings: const [],
    );
    const rosterMember = SingleDayRosterMember(
      personId: 'p1',
      attended: true,
    );

    setUpAll(() {
      registerFallbackValue(
        DateTimeRange(start: DateTime(2026), end: DateTime(2026)),
      );
      registerFallbackValue(const ServiceAnalysisSubject(service));
      registerFallbackValue(DateTime(2026));
    });

    setUp(() {
      dao = _MockMeetingsDAO();
      classesDao = _MockClassesDAO();
      analytics = RecordingAnalyticsProvider();
    });

    void stubAnalysis() {
      when(
        () => dao.getMeetingsAttendanceAnalysis(
          subject: any(named: 'subject'),
          range: any(named: 'range'),
        ),
      ).thenAnswer((_) async => analysis);
    }

    void stubRoster([
      List<SingleDayRosterMember> rosterMembers = const [rosterMember],
    ]) {
      when(
        () => dao.getSingleDayRosterDemographics(
          subject: any(named: 'subject'),
          day: any(named: 'day'),
        ),
      ).thenAnswer((_) async => rosterMembers);
    }

    void stubClasses(List<Class> classes) {
      when(
        () => classesDao.getClassesForService(
          serviceId: any(named: 'serviceId'),
        ),
      ).thenAnswer((_) async => classes);
    }

    MeetingsAnalysisCubit buildCubit({
      MeetingsAnalysisSubject subject = serviceSubject,
      DateTimeRange? initialRange,
    }) => MeetingsAnalysisCubit(
      subject: subject,
      initialRangePreset: CustomDateTimeRangePreset(
        range: initialRange ?? singleDay,
      ),
      dao: dao,
      classesDao: classesDao,
      analyticsService: AnalyticsService([analytics], FakeLoggingService()),
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'a loaded analysis is tracked by its subject and range, not its title',
      setUp: stubAnalysis,
      build: () => buildCubit(initialRange: range),
      verify: (_) => expect(
        analytics.trackedEventsOf<MeetingsAnalysisView>().single,
        isA<MeetingsAnalysisView>()
            .having((event) => event.subject, 'subject', serviceSubject)
            .having(
              (event) => event.rangePreset,
              'rangePreset',
              CustomDateTimeRangePreset(range: range),
            )
            .having((event) => event.isSuccess, 'isSuccess', true),
      ),
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'an analysis that fails to load is tracked as unsuccessful',
      setUp: () => when(
        () => dao.getMeetingsAttendanceAnalysis(
          subject: any(named: 'subject'),
          range: any(named: 'range'),
        ),
      ).thenAnswer((_) async => throw Exception('boom')),
      build: () => buildCubit(initialRange: range),
      errors: () => [isA<Exception>()],
      verify: (_) => expect(
        analytics.trackedEventsOf<MeetingsAnalysisView>().single,
        isA<MeetingsAnalysisView>().having(
          (event) => event.isSuccess,
          'isSuccess',
          false,
        ),
      ),
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'emits Loaded with the range analysis on a multi-day range',
      setUp: stubAnalysis,
      build: () => buildCubit(initialRange: range),
      expect: () => [
        isA<MeetingsAnalysisLoaded>().having(
          (s) => s.analysis,
          'analysis',
          analysis,
        ),
      ],
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'emits SingleDayLoaded with roster and classes on a single day',
      setUp: () {
        stubAnalysis();
        stubRoster();
        stubClasses([class$]);
      },
      build: buildCubit,
      expect: () => [
        isA<MeetingsAnalysisLoaded>()
            .having(
              (s) => s.analysis,
              'analysis',
              isA<SingleDayMeetingsAttendanceAnalysis>(),
            )
            .having(
              (s) => (s.analysis as SingleDayMeetingsAttendanceAnalysis)
                  .rosterMembers,
              'rosterMembers',
              [rosterMember],
            )
            .having(
              (s) =>
                  (s.analysis as SingleDayMeetingsAttendanceAnalysis).classes,
              'classes',
              [class$],
            )
            .having(
              (s) => (s.analysis as SingleDayMeetingsAttendanceAnalysis).title,
              'title',
              service.name,
            ),
      ],
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'a service subject resolves classes through its service id',
      setUp: () {
        stubAnalysis();
        stubRoster();
        stubClasses(const []);
        when(
          () => classesDao.getClassesForService(serviceId: service.id),
        ).thenAnswer((_) async => [class$]);
      },
      build: buildCubit,
      verify: (cubit) {
        expect(
          ((cubit.state as MeetingsAnalysisLoaded).analysis
                  as SingleDayMeetingsAttendanceAnalysis)
              .classes,
          [class$],
        );
      },
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'a meeting subject with a service id resolves classes through it',
      setUp: () {
        stubAnalysis();
        stubRoster();
        stubClasses(const []);
        when(
          () => classesDao.getClassesForService(serviceId: 's1'),
        ).thenAnswer((_) async => [class$]);
      },
      build: () => buildCubit(
        subject: const MeetingAnalysisSubject(
          Meeting(
            id: 'm1',
            name: 'اجتماع',
            audience: MeetingAudience.onlyPersons,
            isArchived: false,
            serviceId: 's1',
          ),
        ),
      ),
      verify: (cubit) {
        expect(
          ((cubit.state as MeetingsAnalysisLoaded).analysis
                  as SingleDayMeetingsAttendanceAnalysis)
              .classes,
          [class$],
        );
      },
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'a meeting subject without a service id loads no classes',
      setUp: () {
        stubAnalysis();
        stubRoster();
      },
      build: () => buildCubit(
        subject: const MeetingAnalysisSubject(
          Meeting(
            id: 'm1',
            name: 'اجتماع',
            audience: MeetingAudience.onlyPersons,
            isArchived: false,
          ),
        ),
      ),
      verify: (cubit) {
        expect(
          ((cubit.state as MeetingsAnalysisLoaded).analysis
                  as SingleDayMeetingsAttendanceAnalysis)
              .classes,
          isEmpty,
        );
      },
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'a class subject resolves to itself',
      setUp: () {
        stubAnalysis();
        stubRoster();
      },
      build: () => buildCubit(subject: const ClassAnalysisSubject(class$)),
      verify: (cubit) {
        expect(
          ((cubit.state as MeetingsAnalysisLoaded).analysis
                  as SingleDayMeetingsAttendanceAnalysis)
              .classes,
          [class$],
        );
      },
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'a group subject loads no classes',
      setUp: () {
        stubAnalysis();
        stubRoster();
      },
      build: () => buildCubit(subject: const GroupAnalysisSubject(group)),
      verify: (cubit) {
        expect(
          ((cubit.state as MeetingsAnalysisLoaded).analysis
                  as SingleDayMeetingsAttendanceAnalysis)
              .classes,
          isEmpty,
        );
      },
    );

    for (final (described, subject, wholeScope) in [
      ('a group', const GroupAnalysisSubject(group), WholeScope.group),
      (
        "a group's meeting",
        MeetingAnalysisSubject(
          Meeting(
            id: 'm1',
            name: 'اجتماع',
            audience: MeetingAudience.personsAndServants,
            isArchived: false,
            groupId: group.id,
          ),
        ),
        WholeScope.group,
      ),
      (
        "a service's meeting",
        MeetingAnalysisSubject(
          Meeting(
            id: 'm1',
            name: 'اجتماع',
            audience: MeetingAudience.personsAndServants,
            isArchived: false,
            serviceId: service.id,
          ),
        ),
        WholeScope.service,
      ),
      ('a service', serviceSubject, WholeScope.service),
    ]) {
      blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
        'the servants of $described are titled '
        '«${wholeScope.servantsLabel}» when they serve all of it',
        setUp: () {
          stubAnalysis();
          stubClasses(const []);
          stubRoster([
            rosterMember,
            const SingleDayRosterMember(
              personId: 's1',
              attended: true,
              asServant: true,
            ),
          ]);
        },
        build: () => buildCubit(subject: subject),
        verify: (cubit) => expect(
          ((cubit.state as MeetingsAnalysisLoaded).analysis
                  as SingleDayMeetingsAttendanceAnalysis)
              .breakdowns
              .last
              .rows
              .single
              .name,
          wholeScope.servantsLabel,
        ),
      );
    }

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'emits Error when the DAO throws',
      setUp: () {
        when(
          () => dao.getMeetingsAttendanceAnalysis(
            subject: any(named: 'subject'),
            range: any(named: 'range'),
          ),
        ).thenAnswer((_) async => throw Exception('boom'));
      },
      build: () => buildCubit(initialRange: range),
      errors: () => [isA<Exception>()],
      expect: () => [isA<MeetingsAnalysisError>()],
    );

    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'reload shows the fresh result of the DAO',
      setUp: () {
        final answers = [analysis, reloadedAnalysis];
        when(
          () => dao.getMeetingsAttendanceAnalysis(
            subject: any(named: 'subject'),
            range: any(named: 'range'),
          ),
        ).thenAnswer((_) async => answers.removeAt(0));
      },
      build: () => buildCubit(initialRange: range),
      act: (cubit) async {
        await cubit.stream.firstWhere((s) => s is MeetingsAnalysisLoaded);
        await cubit.load(CustomDateTimeRangePreset(range: range));
      },
      expect: () => [
        isA<MeetingsAnalysisLoaded>().having(
          (s) => s.analysis,
          'analysis',
          analysis,
        ),
        isA<MeetingsAnalysisLoading>(),
        isA<MeetingsAnalysisLoaded>().having(
          (s) => s.analysis,
          'analysis',
          reloadedAnalysis,
        ),
      ],
    );
  });
}
