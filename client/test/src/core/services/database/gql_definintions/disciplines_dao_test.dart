import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines/__generated__/fragments.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata_dao.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/discipline_links.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_graphql_link.dart';
import '../../../../fakes/recording_subscription_link.dart';

void main() {
  const bachelor = Qualification(
    id: '00000000-0000-0000-0000-0000000000a1',
    name: 'بكالوريوس',
  );
  const commerce = College(
    id: '00000000-0000-0000-0000-0000000000b1',
    name: 'تجارة',
  );
  const accounting = Discipline(
    id: '00000000-0000-0000-0000-0000000000d1',
    name: 'محاسبة',
    qualification: bachelor,
  );
  final storedAccounting = Fragment_Discipline(
    id: accounting.id.toUuid(),
    name: accounting.name,
    qualification: Fragment_Discipline_qualification(
      id: bachelor.id.toUuid(),
      name: bachelor.name,
    ),
  );

  late BehaviorSubject<bool> connectivity;

  PersonMetadataCatalog catalogOver(Link link) => PersonMetadataCatalog(
    MetadataDAO(
      db: DatabaseService(
        DBGraphQLClient(
          connectivityStream: connectivity,
          link: link,
          cache: GraphQLCache(),
          autoChangeFetchPolicy: false,
        ),
        loggingService: FakeLoggingService(),
        queryableFields: const QueryableFields.all(),
      ),
    ),
    AnalyticsService(const [], FakeLoggingService()),
  );

  setUp(() {
    connectivity = BehaviorSubject.seeded(true);
    addTearDown(connectivity.close);
  });

  group('the list of disciplines', () {
    late RecordingSubscriptionLink server;

    Future<List<Discipline>> disciplinesMatching(
      DisciplineLinks links, {
      String? search,
    }) {
      server = RecordingSubscriptionLink({
        'watchAllDisciplines': Subscription_watchAllDisciplines(
          disciplines: [storedAccounting],
        ).toJson(),
      });
      final controller = catalogOver(
        server,
      ).disciplinesMatching(links, Stream.value(search));
      addTearDown(controller.dispose);

      return controller.filteredObjectsStream.first;
    }

    Object? requestedWhere() => server
        .allRequestsNamed('watchAllDisciplines')
        .single
        .variables['where'];

    test('arrives with what each discipline is linked to', () async {
      expect(await disciplinesMatching(const DisciplineLinks()), [accounting]);
    });

    test('asks for a link to the qualification or the college', () async {
      await disciplinesMatching(
        const DisciplineLinks(qualification: bachelor, college: commerce),
      );

      expect(requestedWhere(), [
        {
          '_or': [
            {
              'qualification': {
                'id': {
                  '_in': [bachelor.id],
                },
              },
            },
            {
              'college': {
                'id': {
                  '_in': [commerce.id],
                },
              },
            },
          ],
        },
      ]);
    });

    test('keeps asking for the link while searching', () async {
      const links = DisciplineLinks(college: commerce);

      await disciplinesMatching(links, search: 'محا');

      expect(requestedWhere(), [
        ...links.filters.map((filter) => filter.queryToJson()),
        {
          'name': {'_ilike': '%محا%'},
        },
      ]);
    });

    test(
      'asks for every discipline when there is nothing to link to',
      () async {
        await disciplinesMatching(const DisciplineLinks());

        expect(requestedWhere(), isEmpty);
      },
    );
  });

  group('adding a discipline', () {
    late RecordingGraphQLLink server;

    Future<Discipline> add(DisciplineLinks linkedTo) {
      server = RecordingGraphQLLink(
        Mutation_createDiscipline(
          insertDisciplinesOne: storedAccounting,
        ).toJson(),
      );

      return catalogOver(
        server,
      ).createDiscipline(accounting.name, linkedTo: linkedTo);
    }

    test('sends its name and what it is linked to', () async {
      await add(const DisciplineLinks(college: commerce));

      expect(server.requests.single.variables['object'], {
        'name': accounting.name,
        'collegeId': commerce.id,
      });
    });

    test(
      'that is already in the list gives the one the server holds',
      () async {
        final added = await add(const DisciplineLinks(qualification: bachelor));

        expect(added, accounting);
      },
    );
  });
}
