import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart' hide Store;
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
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
