import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/stores_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart' hide Store;
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_graphql_link.dart';

void main() {
  const typedAddress = Address(
    area: Area(id: '00000000-0000-0000-0000-0000000000a1', name: 'شبرا'),
    street: Street(id: '00000000-0000-0000-0000-0000000000b1', name: 'النيل'),
  );
  const family = Family(
    id: '00000000-0000-0000-0000-0000000000f1',
    name: 'عائلة',
  );
  const store = Store(
    id: '00000000-0000-0000-0000-0000000000c1',
    name: 'محل',
  );

  late DatabaseService database;

  setUp(() {
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
    ]);
    addTearDown(resetGlobalProviderContainer);
    final connectivity = BehaviorSubject.seeded(true);
    addTearDown(connectivity.close);
    database = DatabaseService(
      DBGraphQLClient(
        connectivityStream: connectivity,
        link: RecordingGraphQLLink(const {}),
        cache: GraphQLCache(),
        autoChangeFetchPolicy: false,
      ),
      queryableFields: const QueryableFields.all(),
      loggingService: FakeLoggingService(),
    );
  });

  test('saving a first address on a family that has none fails instead of '
      'losing the address', () async {
    await expectLater(
      () async => FamiliesDAO(db: database).updateObject(
        oldObject: family,
        newObject: family.copyWith(address: typedAddress),
      ),
      throwsA(isA<ObjectUpdateNotSavedException>()),
    );
  });

  test('saving a first address on a store that has none fails instead of '
      'losing the address', () async {
    await expectLater(
      () async => StoresDAO(db: database).updateObject(
        oldObject: store,
        newObject: store.copyWith(address: typedAddress),
      ),
      throwsA(isA<ObjectUpdateNotSavedException>()),
    );
  });
}
