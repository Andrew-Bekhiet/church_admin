import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/fragments.gql.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_graphql_link.dart';

void main() {
  group('the roster of a meeting', () {
    const meetingId = '00000000-0000-0000-0000-0000000000c1';
    const rosterPersonId = '00000000-0000-0000-0000-0000000000e1';
    final secondPrimary = StudyYear(order: 2, name: 'ثانية ابتدائي');
    final fifthPrimary = StudyYear(order: 5, name: 'خامسة ابتدائي');
    final secondPreparatory = StudyYear(order: 8, name: 'ثانية إعدادي');

    Query_historyMeetingRoster_historyMeetingRoster rosterRow({
      required bool asServant,
      required List<int>? servedStudyYears,
      int? ownStudyYear,
    }) => Query_historyMeetingRoster_historyMeetingRoster(
      meetingId: meetingId.toUuid(),
      personId: rosterPersonId.toUuid(),
      name: 'مينا',
      gender: true,
      asServant: asServant,
      servedStudyYears: servedStudyYears,
      studyYearId: ownStudyYear,
    );

    MeetingsDAO daoAnswering({
      required Query_historyMeetingRoster_historyMeetingRoster row,
      required List<StudyYear> studyYears,
    }) {
      final connectivity = BehaviorSubject.seeded(true);
      addTearDown(connectivity.close);

      return MeetingsDAO(
        db: DatabaseService(
          DBGraphQLClient(
            connectivityStream: connectivity,
            link: RecordingGraphQLLink(
              Query_historyMeetingRoster(
                historyMeetingRoster: [row],
                studyYears: [
                  for (final studyYear in studyYears)
                    Fragment_StudyYear(
                      order: studyYear.order,
                      name: studyYear.name,
                    ),
                ],
              ).toJson(),
            ),
            cache: GraphQLCache(),
            autoChangeFetchPolicy: false,
          ),
          queryableFields: const QueryableFields.all(),
          loggingService: FakeLoggingService(),
        ),
      );
    }

    test('a servant of two study years comes with both of them, '
        'named', () async {
      final dao = daoAnswering(
        row: rosterRow(
          asServant: true,
          servedStudyYears: [secondPrimary.order, secondPreparatory.order],
        ),
        studyYears: [secondPrimary, fifthPrimary, secondPreparatory],
      );

      final roster = await dao.getMeetingRoster(
        meetingId: meetingId,
        groupByStudyYear: true,
      );

      expect(roster.single.servedStudyYears, [
        secondPrimary,
        secondPreparatory,
      ]);
    });

    test('a servant of the whole service comes as serving all of it', () async {
      final dao = daoAnswering(
        row: rosterRow(asServant: true, servedStudyYears: const []),
        studyYears: [secondPrimary],
      );

      final roster = await dao.getMeetingRoster(
        meetingId: meetingId,
        groupByStudyYear: true,
      );

      expect(roster.single.servesWholeScope, isTrue);
    });

    test('a servant of a study year that no longer exists still comes with '
        'that study year, unnamed', () async {
      const removedStudyYearOrder = 9;
      final dao = daoAnswering(
        row: rosterRow(
          asServant: true,
          servedStudyYears: [removedStudyYearOrder],
        ),
        studyYears: [secondPrimary],
      );

      final roster = await dao.getMeetingRoster(
        meetingId: meetingId,
        groupByStudyYear: true,
      );

      expect(roster.single.servedStudyYears, [
        StudyYear(order: removedStudyYearOrder, name: ''),
      ]);
    });

    test('a person who does not serve is not taken for a servant of the whole '
        'service', () async {
      final dao = daoAnswering(
        row: rosterRow(asServant: false, servedStudyYears: null),
        studyYears: [secondPrimary],
      );

      final roster = await dao.getMeetingRoster(
        meetingId: meetingId,
        groupByStudyYear: true,
      );

      expect(roster.single.servesWholeScope, isFalse);
    });

    test('a person comes with their own study year, named', () async {
      final dao = daoAnswering(
        row: rosterRow(
          asServant: false,
          servedStudyYears: null,
          ownStudyYear: fifthPrimary.order,
        ),
        studyYears: [secondPrimary, fifthPrimary],
      );

      final roster = await dao.getMeetingRoster(
        meetingId: meetingId,
        groupByStudyYear: true,
      );

      expect(roster.single.person.studyYear, fifthPrimary);
    });
  });
}
