import 'dart:math';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../graphql_response_projector.dart';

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

  MeetingsDAO daoServing(List<Meeting> storedMeetings) => MeetingsDAO(
    db: DatabaseService(
      DBGraphQLClient(
        connectivityStream: connectivity,
        link: _MeetingsServerLink(storedMeetings, personId: personId),
        cache: GraphQLCache(),
        autoChangeFetchPolicy: false,
      ),
    ),
  );

  Future<List<String>> listedNames(List<Meeting> storedMeetings) async {
    final meetings = await daoServing(
      storedMeetings,
    ).streamAllByServiceStudyYearAndGender().first;

    return [for (final meeting in meetings) meeting.name];
  }

  List<Meeting> meetingsInTheirExpectedOrder() {
    final kg = service('خدمة KG', studyYears: (-4, 0));
    final primary = service('خدمة ابتدائي', studyYears: (1, 6));
    final elementary = service('خدمة إعدادي', studyYears: (7, 9));

    return [
      serviceMeeting('مدارس أحد KG', kg),
      serviceMeeting('مدارس أحد ابتدائي', primary),
      serviceMeeting('اجتماع إعدادي', elementary),
      serviceMeeting('بنين إعدادي', elementary, gender: Gender.male),
      serviceMeeting('بنات إعدادي', elementary, gender: Gender.female),
      groupMeeting('اجتماع الأنشطة', group('أنشطة')),
    ];
  }

  test(
    'meetings are listed by the study years of their service, then for both '
    'genders before boys before girls, with group meetings last',
    () async {
      final expected = meetingsInTheirExpectedOrder();

      expect(
        await listedNames(expected.shuffled(Random(165))),
        [for (final meeting in expected) meeting.name],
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

  test('the meetings of an analysis are listed in the same order', () async {
    final expected = meetingsInTheirExpectedOrder();

    final analysis =
        await daoServing(
          expected.shuffled(Random(165)),
        ).getMeetingsAttendanceAnalysis(
          subject: ServiceAnalysisSubject(expected.first.service!),
          range: range,
        );

    expect(
      [for (final summary in analysis.meetings) summary.meeting.name],
      [for (final meeting in expected) meeting.name],
    );
  });

  test("a person's meetings are listed in the same order", () async {
    final expected = meetingsInTheirExpectedOrder();

    final meetings = await daoServing(
      expected.shuffled(Random(165)),
    ).getPersonMeetings(personId: personId);

    expect(
      [for (final meeting in meetings) meeting.name],
      [for (final meeting in expected) meeting.name],
    );
  });

  test(
    "a person's attendance is listed in the same order, whatever order the "
    'meetings were picked in',
    () async {
      final expected = meetingsInTheirExpectedOrder();
      final picked = expected.shuffled(Random(165));

      final analyses = await daoServing(picked).getPersonAttendanceAnalysis(
        personId: personId,
        range: range,
        meetings: picked,
      );

      expect(
        [for (final analysis in analyses) analysis.meeting.name],
        [for (final meeting in expected) meeting.name],
      );
    },
  );
}

/// Orders its rows by the `orderBy` of each query, as Postgres does.
class _MeetingsServerLink extends Link {
  final List<Meeting> meetings;
  final String personId;

  _MeetingsServerLink(this.meetings, {required this.personId});

  @override
  Stream<Response> request(Request request, [NextLink? forward]) {
    final variables = Json.from(request.variables);

    return Stream.value(
      Response(
        data: GraphQLResponseProjector(request.operation.document).respond({
          'historyMeetings': _ordered(
            [
              for (final meeting in meetings)
                {..._rowOf(meeting), 'days': <Json>[]},
            ],
            variables['meetingsOrderBy'] ?? variables['orderBy'],
          ),
          'historyMeetingRoster': _ordered(
            [
              for (final meeting in meetings)
                {
                  '__typename': 'HistoryMeetingRoster',
                  'personId': personId,
                  'asServant': false,
                  'meetingId': meeting.id,
                  'meeting': _rowOf(meeting),
                  'attendanceHistory': <Json>[],
                },
            ],
            request.operation.operationName == 'personMeetings'
                ? variables['orderBy']
                : const <Json>[],
          ),
        }),
        response: const {},
      ),
    );
  }

  Json _rowOf(Meeting meeting) => {
    ...meeting.toJson(),
    '__typename': 'HistoryMeetings',
    if (meeting.service case final service?)
      'service': {
        ...service.toJson(),
        '__typename': 'Services',
        'userCanEdit': false,
      },
    if (meeting.group case final group?)
      'group': {
        ...group.toJson(),
        '__typename': 'Groups',
        'userCanEdit': false,
      },
  };

  List<Json> _ordered(List<Json> rows, Object? orderBy) => rows.sorted(
    (a, b) => [
      for (final clause in orderBy! as List) _compareBy(clause as Map, a, b),
    ].firstWhere((order) => order != 0, orElse: () => 0),
  );

  int _compareBy(Map clause, Map? a, Map? b) {
    final MapEntry(key: field, value: direction) = clause.entries.single;
    final aValue = a?[field];
    final bValue = b?[field];

    if (direction is Map) {
      return _compareBy(direction, aValue as Map?, bValue as Map?);
    }

    final isAscending = (direction as String).startsWith('ASC');
    final areNullsFirst = switch (direction) {
      'ASC' => false,
      'DESC' => true,
      _ => direction.endsWith('NULLS_FIRST'),
    };

    return switch ((aValue, bValue)) {
      (null, null) => 0,
      (null, _) => areNullsFirst ? -1 : 1,
      (_, null) => areNullsFirst ? 1 : -1,
      (final aValue, final bValue) =>
        _comparable(aValue).compareTo(_comparable(bValue)) *
            (isAscending ? 1 : -1),
    };
  }

  Comparable<Object> _comparable(Object? value) => switch (value) {
    true => 1 as Comparable<Object>,
    false => 0 as Comparable<Object>,
    _ => value! as Comparable<Object>,
  };
}
