import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/ordering_meetings_link.dart';

void main() {
  var lastUsedId = 0;
  String allocateNextId() =>
      '00000000-0000-0000-0000-${'${++lastUsedId}'.padLeft(12, '0')}';

  Service createService(String name, {required (int, int) studyYears}) =>
      Service(
        id: allocateNextId(),
        name: name,
        studyYearFromId: studyYears.$1,
        studyYearToId: studyYears.$2,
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

  DatabaseService createDatabase({required List<Meeting> meetings}) =>
      DatabaseService(
        DBGraphQLClient(
          connectivityStream: connectivity,
          link: OrderingMeetingsLink(meetings: meetings),
          cache: GraphQLCache(),
          autoChangeFetchPolicy: false,
        ),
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
      shown?.meetings?.map((meeting) => meeting.name),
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
      shown?.meetings?.map((meeting) => meeting.name),
      [for (final meeting in expected) meeting.name],
    );
  });
}
