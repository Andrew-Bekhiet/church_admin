import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/groups_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_logging_service.dart';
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

  setUp(() => connectivity = BehaviorSubject.seeded(true));

  tearDown(() => connectivity.close());

  DatabaseService createDatabase({required List<Meeting> meetings}) =>
      DatabaseService(
        DBGraphQLClient(
          connectivityStream: connectivity,
          link: OrderingMeetingsLink(meetings: meetings),
          cache: GraphQLCache(),
          autoChangeFetchPolicy: false,
        ),
        queryableFields: const QueryableFields.all(),
        loggingService: FakeLoggingService(),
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
