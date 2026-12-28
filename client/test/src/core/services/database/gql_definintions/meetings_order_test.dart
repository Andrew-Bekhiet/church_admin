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
  String allocateNextId() =>
      '00000000-0000-0000-0000-${'${++lastUsedId}'.padLeft(12, '0')}';

  Service createService(String name, {(int, int)? studyYears}) => Service(
    id: allocateNextId(),
    name: name,
    studyYearFromId: studyYears?.$1,
    studyYearToId: studyYears?.$2,
  );

  Meeting createServiceMeeting(
    String name,
    Service service, {
    int? studyYear,
    Gender gender = Gender.any,
  }) => Meeting(
    id: allocateNextId(),
    name: name,
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    service: service,
    serviceId: service.id,
    serviceStudyYear: studyYear,
    serviceGender: gender,
  );

  Group createGroup(String name) => Group(id: allocateNextId(), name: name);

  Meeting createGroupMeeting(String name, Group group) => Meeting(
    id: allocateNextId(),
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

  DatabaseService createDatabase({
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

  MeetingsDAO createMeetingsDao({
    List<Meeting> meetings = const [],
    List<OrderingMeetingsRosterRow> rosterRows = const [],
  }) => MeetingsDAO(
    db: createDatabase(meetings: meetings, rosterRows: rosterRows),
  );

  Future<List<String>> loadOrderedMeetingNames(
    List<Meeting> storedMeetings,
  ) async {
    final meetings = createMeetingsDao(
      meetings: storedMeetings,
    ).streamAllInListingOrder();
    addTearDown(meetings.dispose);

    return [for (final meeting in await meetings.first) meeting.name];
  }

  test(
    'meetings are listed by the study years of their service, then for both '
    'genders before boys before girls, with group meetings last',
    () async {
      final kg = createService('خدمة KG', studyYears: (-4, 0));
      final primary = createService('خدمة ابتدائي', studyYears: (1, 6));
      final preparatory = createService('خدمة إعدادي', studyYears: (7, 9));

      expect(
        await loadOrderedMeetingNames([
          createServiceMeeting(
            'بنات إعدادي',
            preparatory,
            gender: Gender.female,
          ),
          createGroupMeeting('اجتماع الأنشطة', createGroup('أنشطة')),
          createServiceMeeting('مدارس أحد ابتدائي', primary),
          createServiceMeeting('بنين إعدادي', preparatory, gender: Gender.male),
          createServiceMeeting('اجتماع إعدادي', preparatory),
          createServiceMeeting('مدارس أحد KG', kg),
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
      final primary = createService('خدمة ابتدائي', studyYears: (1, 6));
      final preparatory = createService('خدمة إعدادي', studyYears: (7, 9));

      expect(
        await loadOrderedMeetingNames([
          createServiceMeeting('أولى إعدادي', preparatory, studyYear: 7),
          createServiceMeeting('أولى ابتدائي', primary, studyYear: 1),
          createServiceMeeting('كل إعدادي', preparatory),
          createServiceMeeting('كل ابتدائي', primary),
        ]),
        ['كل ابتدائي', 'أولى ابتدائي', 'كل إعدادي', 'أولى إعدادي'],
      );
    },
  );

  test(
    "a service's meeting for all its study years comes before its meetings "
    'for one study year, which follow each other by year and not by gender',
    () async {
      final preparatory = createService('خدمة إعدادي', studyYears: (7, 9));

      expect(
        await loadOrderedMeetingNames([
          createServiceMeeting('ب', preparatory, studyYear: 8),
          createServiceMeeting(
            'ج',
            preparatory,
            studyYear: 7,
            gender: Gender.female,
          ),
          createServiceMeeting('د', preparatory, gender: Gender.female),
        ]),
        ['د', 'ج', 'ب'],
      );
    },
  );

  test(
    'a service starting at an earlier study year comes first even when it '
    'ends later',
    () async {
      final secondaryStart = createService('أ', studyYears: (10, 10));
      final wholeSchool = createService('ب', studyYears: (1, 12));

      expect(
        await loadOrderedMeetingNames([
          createServiceMeeting('أولى ثانوي', secondaryStart),
          createServiceMeeting('كل المراحل', wholeSchool),
        ]),
        ['كل المراحل', 'أولى ثانوي'],
      );
    },
  );

  test(
    'services starting at the same study year are listed by the one they end '
    'at',
    () async {
      final wholeSchool = createService('أ', studyYears: (1, 12));
      final primary = createService('ب', studyYears: (1, 6));

      expect(
        await loadOrderedMeetingNames([
          createServiceMeeting('كل المراحل', wholeSchool),
          createServiceMeeting('ابتدائي', primary),
        ]),
        ['ابتدائي', 'كل المراحل'],
      );
    },
  );

  test(
    'services without study years come after the ones that have them, each '
    'keeping its meetings together',
    () async {
      final graduates = createService('أ خريجين');
      final university = createService('ب جامعة');
      final secondary = createService('ج ثانوي', studyYears: (10, 12));

      expect(
        await loadOrderedMeetingNames([
          createServiceMeeting('جامعة', university),
          createServiceMeeting('خريجات', graduates, gender: Gender.female),
          createServiceMeeting('ثانوي', secondary),
          createServiceMeeting('خريجين', graduates, gender: Gender.male),
        ]),
        ['ثانوي', 'خريجين', 'خريجات', 'جامعة'],
      );
    },
  );

  test(
    'group meetings are listed by the name of their group before their own',
    () async {
      final choir = createGroup('كورال');

      expect(
        await loadOrderedMeetingNames([
          createGroupMeeting('أ', createGroup('مسرح')),
          createGroupMeeting('ي', choir),
          createGroupMeeting('ب', choir),
        ]),
        ['ب', 'ي', 'أ'],
      );
    },
  );

  test(
    'two groups with the same name each keep their meetings together',
    () async {
      final primaryChoir = createGroup('كورال');
      final secondaryChoir = createGroup('كورال');

      expect(
        await loadOrderedMeetingNames([
          createGroupMeeting('أ', secondaryChoir),
          createGroupMeeting('ب', primaryChoir),
          createGroupMeeting('ج', secondaryChoir),
          createGroupMeeting('د', primaryChoir),
        ]),
        ['ب', 'د', 'أ', 'ج'],
      );
    },
  );

  test(
    'a meeting whose group cannot be read still comes after the meetings of '
    'services',
    () async {
      final readableGroupMeeting = createGroupMeeting(
        'أ',
        createGroup('كورال'),
      );

      expect(
        await loadOrderedMeetingNames([
          Meeting(
            id: allocateNextId(),
            name: 'مجموعة محذوفة',
            audience: MeetingAudience.onlyPersons,
            isArchived: false,
            groupId: allocateNextId(),
          ),
          readableGroupMeeting,
          createServiceMeeting('جامعة', createService('خدمة جامعة')),
        ]),
        ['جامعة', 'مجموعة محذوفة', readableGroupMeeting.name],
      );
    },
  );

  test("a service's own meetings are listed in the same order", () async {
    final preparatory = createService('خدمة إعدادي', studyYears: (7, 9));
    final expected = [
      createServiceMeeting('اجتماع إعدادي', preparatory),
      createServiceMeeting('بنين إعدادي', preparatory, gender: Gender.male),
      createServiceMeeting('بنات إعدادي', preparatory, gender: Gender.female),
      createServiceMeeting('أولى إعدادي', preparatory, studyYear: 7),
    ];

    final shown = await ServicesDAO(
      db: createDatabase(meetings: expected.reversed.toList()),
    ).streamSingleById(id: preparatory.id).first;

    expect(
      [for (final meeting in shown!.meetings!) meeting.name],
      [for (final meeting in expected) meeting.name],
    );
  });

  test("a group's own meetings are listed by name", () async {
    final choir = createGroup('كورال');
    final expected = [
      createGroupMeeting('أ', choir),
      createGroupMeeting('ب', choir),
    ];

    final shown = await GroupsDAO(
      db: createDatabase(meetings: expected.reversed.toList()),
    ).streamSingleById(id: choir.id).first;

    expect(
      [for (final meeting in shown!.meetings!) meeting.name],
      [for (final meeting in expected) meeting.name],
    );
  });

  test('the meetings of an analysis are listed in the same order', () async {
    final preparatory = createService('خدمة إعدادي', studyYears: (7, 9));

    final analysis =
        await createMeetingsDao(
          meetings: [
            createServiceMeeting('أ بنات', preparatory, gender: Gender.female),
            createServiceMeeting('ب بنين', preparatory, gender: Gender.male),
            createServiceMeeting('ج الكل', preparatory),
          ],
        ).getMeetingsAttendanceAnalysis(
          subject: ServiceAnalysisSubject(preparatory),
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
      final kg = createService('خدمة KG', studyYears: (-4, 0));
      final storedMeetings = [
        createGroupMeeting('أ كورال', createGroup('كورال')),
        createServiceMeeting('ب مدارس أحد', kg),
      ];

      final meetings = await createMeetingsDao(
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
      final kg = createService('خدمة KG', studyYears: (-4, 0));
      final picked = [
        createGroupMeeting('أ كورال', createGroup('كورال')),
        createServiceMeeting('ب مدارس أحد', kg),
      ];

      final analyses =
          await createMeetingsDao(
            meetings: picked,
            rosterRows: [
              for (final asServant in [true, false])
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

  test(
    'the attendance of a person in a meeting that can no longer be read stays '
    'listed, with no held days and after the readable ones',
    () async {
      final kg = createService('خدمة KG', studyYears: (-4, 0));
      final unreadableMeeting = createServiceMeeting('أ مدارس أحد', kg);
      final readableMeeting = createGroupMeeting(
        'ب كورال',
        createGroup('كورال'),
      );

      final analyses =
          await createMeetingsDao(
            meetings: [readableMeeting],
            rosterRows: [
              for (final meeting in [unreadableMeeting, readableMeeting])
                (personId: personId, meeting: meeting, asServant: true),
            ],
          ).getPersonAttendanceAnalysis(
            personId: personId,
            range: range,
            meetings: [unreadableMeeting, readableMeeting],
          );

      expect(
        [for (final analysis in analyses) analysis.meeting.name],
        [readableMeeting.name, unreadableMeeting.name],
      );
      expect(analyses.last.heldDays, isEmpty);
    },
  );
}
