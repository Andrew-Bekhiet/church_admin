import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/areas_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../fakes/fake_logging_service.dart';

void main() {
  test('creating an object the server answers without data fails as a failed '
      'operation', () async {
    final connectivity = BehaviorSubject.seeded(true);
    addTearDown(connectivity.close);
    final areas = AreasDAO(
      db: DatabaseService(
        DBGraphQLClient(
          connectivityStream: connectivity,
          link: Link.function(
            (_, [_]) => Stream.value(const Response(response: {})),
          ),
          cache: GraphQLCache(),
          autoChangeFetchPolicy: false,
        ),
        queryableFields: const QueryableFields.all(),
        loggingService: FakeLoggingService(),
      ),
    );

    await expectLater(
      areas.createObject(
        newObject: const Area(
          id: '00000000-0000-0000-0000-0000000000a1',
          name: 'شبرا',
        ),
      ),
      throwsA(isA<OperationException>()),
    );
  });
}
