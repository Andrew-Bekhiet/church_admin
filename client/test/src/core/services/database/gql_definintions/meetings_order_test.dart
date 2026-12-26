import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/ordering_meetings_link.dart';

void main() {
  const personId = '00000000-0000-0000-0000-0000000000f1';
  final range = DateTimeRange(
    start: DateTime.utc(2026, 7),
    end: DateTime.utc(2026, 7, 31),
  );

  var lastUsedId = 0;
  String nextId() =>
      '00000000-0000-0000-0000-${'${++lastUsedId}'.padLeft(12, '0')}';

  Service service(String name, {(int, int)? studyYears}) => Service(
    id: nextId(),
    name: name,
    studyYearFromId: studyYears?.$1,
    studyYearToId: studyYears?.$2,
  );

  Meeting serviceMeeting(
    String name,
    Service service, {
    int? studyYear,
    Gender gender = Gender.any,
  }) => Meeting(
    id: nextId(),
    name: name,
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    service: service,
    serviceId: service.id,
    serviceStudyYear: studyYear,
    serviceGender: gender,
  );

  Group group(String name) => Group(id: nextId(), name: name);

  Meeting groupMeeting(String name, Group group) => Meeting(
    id: nextId(),
    name: name,
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    group: group,
    groupId: group.id,
  );

  late BehaviorSubject<bool> connectivity;

  setUp(() {
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
    ]);
    connectivity = BehaviorSubject.seeded(true);
  });

  tearDown(() async {
    await connectivity.close();
    resetGlobalProviderContainer();
  });

  DatabaseService databaseServing({
    List<Meeting> meetings = const [],
    List<OrderingMeetingsRosterRow> rosterRows = const [],
  }) => DatabaseService(
    DBGraphQLClient(
      connectivityStream: connectivity,
      link: OrderingMeetingsLink(meetings: meetings, rosterRows: rosterRows),
      cache: GraphQLCache(),
      autoChangeFetchPolicy: false,
    ),
  );

  MeetingsDAO daoServing({
    List<Meeting> meetings = const [],
    List<OrderingMeetingsRosterRow> rosterRows = const [],
  }) => MeetingsDAO(
    db: databaseServing(meetings: meetings, rosterRows: rosterRows),
  );

  Future<List<String>> listedNames(List<Meeting> storedMeetings) async {
    final meetings = await daoServing(
      meetings: storedMeetings,
    ).streamAllByServiceStudyYearAndGender().first;

    return [for (final meeting in meetings) meeting.name];
  }

  test(
    'meetings are listed by the study years of their service, then for both '
    'genders before boys before girls, with group meetings last',
    () async {
      final kg = service('خدمة KG', studyYears: (-4, 0));
      final primary = service('خدمة ابتدائي', studyYears: (1, 6));
      final elementary = service('خدمة إعدادي', studyYears: (7, 9));

      expect(
        await listedNames([
          serviceMeeting('بنات إعدادي', elementary, gender: Gender.female),
          groupMeeting('اجتماع الأنشطة', group('أنشطة')),
          serviceMeeting('مدارس أحد ابتدائي', primary),
          serviceMeeting('بنين إعدادي', elementary, gender: Gender.male),
          serviceMeeting('اجتماع إعدادي', elementary),
          serviceMeeting('مدارس أحد KG', kg),
        ]),
        [
          'مدارس أحد KG',
          'مدارس أحد ابتدائي',
          'اجتماع إعدادي',
          'بنين إعدادي',
          'بنات إعدادي',
          'اجتماع الأنشطة',
        ],
      );
    },
  );

  test(
    "a service's meetings for one study year stay with its other meetings",
    () async {
      final primary = service('خدمة ابتدائي', studyYears: (1, 6));
      final elementary = service('خدمة إعدادي', studyYears: (7, 9));

      expect(
        await listedNames([
          serviceMeeting('أولى إعدادي', elementary, studyYear: 7),
          serviceMeeting('أولى ابتدائي', primary, studyYear: 1),
          serviceMeeting('كل إعدادي', elementary),
          serviceMeeting('كل ابتدائي', primary),
        ]),
        ['كل ابتدائي', 'أولى ابتدائي', 'كل إعدادي', 'أولى إعدادي'],
      );
    },
  );

  test(
    "a service's meeting for all its study years comes before its meetings "
    'for one study year, which follow each other by year and not by gender',
    () async {
      final elementary = service('خدمة إعدادي', studyYears: (7, 9));

      expect(
        await listedNames([
          serviceMeeting('ب', elementary, studyYear: 8),
          serviceMeeting(
            'ج',
            elementary,
            studyYear: 7,
            gender: Gender.female,
          ),
          serviceMeeting('د', elementary, gender: Gender.female),
        ]),
        ['د', 'ج', 'ب'],
      );
    },
  );

  test(
    'a service starting at an earlier study year comes first even when it '
    'ends later',
    () async {
      final secondaryStart = service('أ', studyYears: (10, 10));
      final wholeSchool = service('ب', studyYears: (1, 12));

      expect(
        await listedNames([
          serviceMeeting('أولى ثانوي', secondaryStart),
          serviceMeeting('كل المراحل', wholeSchool),
        ]),
        ['كل المراحل', 'أولى ثانوي'],
      );
    },
  );

  test(
    'services starting at the same study year are listed by the one they end '
    'at',
    () async {
      final wholeSchool = service('أ', studyYears: (1, 12));
      final primary = service('ب', studyYears: (1, 6));

      expect(
        await listedNames([
          serviceMeeting('كل المراحل', wholeSchool),
          serviceMeeting('ابتدائي', primary),
        ]),
        ['ابتدائي', 'كل المراحل'],
      );
    },
  );

  test(
    'services without study years come after the ones that have them, each '
    'keeping its meetings together',
    () async {
      final graduates = service('أ خريجين');
      final university = service('ب جامعة');
      final secondary = service('ج ثانوي', studyYears: (10, 12));

      expect(
        await listedNames([
          serviceMeeting('جامعة', university),
          serviceMeeting('خريجات', graduates, gender: Gender.female),
          serviceMeeting('ثانوي', secondary),
          serviceMeeting('خريجين', graduates, gender: Gender.male),
        ]),
        ['ثانوي', 'خريجين', 'خريجات', 'جامعة'],
      );
    },
  );

  test(
    'group meetings are listed by the name of their group before their own',
    () async {
      final choir = group('كورال');

      expect(
        await listedNames([
          groupMeeting('أ', group('مسرح')),
          groupMeeting('ي', choir),
          groupMeeting('ب', choir),
        ]),
        ['ب', 'ي', 'أ'],
      );
    },
  );

  test(
    'two groups with the same name each keep their meetings together',
    () async {
      final primaryChoir = group('كورال');
      final secondaryChoir = group('كورال');

      expect(
        await listedNames([
          groupMeeting('أ', secondaryChoir),
          groupMeeting('ب', primaryChoir),
          groupMeeting('ج', secondaryChoir),
          groupMeeting('د', primaryChoir),
        ]),
        ['ب', 'د', 'أ', 'ج'],
      );
    },
  );

  test(
    'a meeting whose group cannot be read still comes after the meetings of '
    'services',
    () async {
      final readableGroupMeeting = groupMeeting('أ', group('كورال'));

      expect(
        await listedNames([
          Meeting(
            id: nextId(),
            name: 'مجموعة محذوفة',
            audience: MeetingAudience.onlyPersons,
            isArchived: false,
            groupId: nextId(),
          ),
          readableGroupMeeting,
          serviceMeeting('جامعة', service('خدمة جامعة')),
        ]),
        ['جامعة', 'مجموعة محذوفة', readableGroupMeeting.name],
      );
    },
  );

  test("a service's own meetings are listed in the same order", () async {
    final preparatory = service('خدمة إعدادي', studyYears: (7, 9));
    final expected = [
      serviceMeeting('اجتماع إعدادي', preparatory),
      serviceMeeting('بنين إعدادي', preparatory, gender: Gender.male),
      serviceMeeting('بنات إعدادي', preparatory, gender: Gender.female),
      serviceMeeting('أولى إعدادي', preparatory, studyYear: 7),
    ];

    final shown = await ServicesDAO(
      db: databaseServing(meetings: expected.reversed.toList()),
    ).streamSingleById(id: preparatory.id).first;

    expect(
      [for (final meeting in shown!.meetings!) meeting.name],
      [for (final meeting in expected) meeting.name],
    );
  });

  test("a group's own meetings are listed by name", () async {
    final choir = group('كورال');
    final expected = [groupMeeting('أ', choir), groupMeeting('ب', choir)];

    final shown = await GroupsDAO(
      db: databaseServing(meetings: expected.reversed.toList()),
    ).streamSingleById(id: choir.id).first;

    expect(
      [for (final meeting in shown!.meetings!) meeting.name],
      [for (final meeting in expected) meeting.name],
    );
  });

  test('the meetings of an analysis are listed in the same order', () async {
    final elementary = service('خدمة إعدادي', studyYears: (7, 9));

    final analysis =
        await daoServing(
          meetings: [
            serviceMeeting('أ بنات', elementary, gender: Gender.female),
            serviceMeeting('ب بنين', elementary, gender: Gender.male),
            serviceMeeting('ج الكل', elementary),
          ],
        ).getMeetingsAttendanceAnalysis(
          subject: ServiceAnalysisSubject(elementary),
          range: range,
        );

    expect(
      [for (final summary in analysis.meetings) summary.meeting.name],
      ['ج الكل', 'ب بنين', 'أ بنات'],
    );
  });

  test(
    'the meetings of a person are listed in the same order, each once even '
    'when they both attend and serve in it',
    () async {
      final kg = service('خدمة KG', studyYears: (-4, 0));
      final storedMeetings = [
        groupMeeting('أ كورال', group('كورال')),
        serviceMeeting('ب مدارس أحد', kg),
      ];

      final meetings = await daoServing(
        rosterRows: [
          for (final asServant in [false, true])
            for (final meeting in storedMeetings)
              (personId: personId, meeting: meeting, asServant: asServant),
        ],
      ).getPersonMeetings(personId: personId);

      expect(
        [for (final meeting in meetings) meeting.name],
        ['ب مدارس أحد', 'أ كورال'],
      );
    },
  );

  test(
    'the attendance of a person is listed in the same order, whatever order '
    'the meetings were picked in, as attendee before servant',
    () async {
      final kg = service('خدمة KG', studyYears: (-4, 0));
      final picked = [
        groupMeeting('أ كورال', group('كورال')),
        serviceMeeting('ب مدارس أحد', kg),
      ];

      final analyses =
          await daoServing(
            meetings: picked,
            rosterRows: [
              for (final asServant in [false, true])
                for (final meeting in picked)
                  (personId: personId, meeting: meeting, asServant: asServant),
            ],
          ).getPersonAttendanceAnalysis(
            personId: personId,
            range: range,
            meetings: picked,
          );

      expect(
        [
          for (final PersonMeetingAttendanceAnalysis(:meeting, :asServant)
              in analyses)
            (meeting.name, asServant),
        ],
        [
          ('ب مدارس أحد', false),
          ('ب مدارس أحد', true),
          ('أ كورال', false),
          ('أ كورال', true),
        ],
      );
    },
  );
}
