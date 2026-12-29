import 'package:church_admin/src/core/graphql/gql_kv_store.dart';
import 'package:church_admin/src/core/graphql/gql_type_policies.dart';
import 'package:church_admin/src/core/graphql/links/add_auth_link.dart';
import 'package:church_admin/src/core/graphql/links/auth_link_credentials.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/encryption/encryption_service.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:riverpod/riverpod.dart';
import 'package:rxdart/rxdart.dart';

final encryptionServiceProvider = Provider<EncryptionService>(
  (ref) => EncryptionService(secureStorage: ref.watch(secureStorageProvider)),
);

final Provider<DatabaseService> databaseServiceProvider =
    Provider<DatabaseService>(
      (ref) => DatabaseService(
        ref.watch(graphQLClientProvider),
        queryableFields: ref.watch(QueryableFields.provider),
        loggingService: ref.watch(loggingServiceProvider),
      ),
    );

final graphQLClientProvider = Provider<DBGraphQLClient>(
  (ref) {
    final loggingService = ref.read(loggingServiceProvider);

    return DBGraphQLClient(
      defaultPolicies: DefaultPolicies(
        query: Policies(fetch: FetchPolicy.cacheAndNetwork),
        watchQuery: Policies(fetch: FetchPolicy.cacheAndNetwork),
        subscribe: Policies(fetch: FetchPolicy.cacheAndNetwork),
      ),
      link: Link.concat(
        loggingService.loggingLink,
        ref.watch(addAuthLinkProvider),
      ),
      cache: GraphQLCache(
        store: ref.watch(graphQLCacheStore),
        typePolicies: GqlTypePolicies.policies,
      ),
      connectivityStream: ref
          .watch(connectivityServiceProvider)
          .connectivityStream,
    );
  },
);

final addAuthLinkProvider = Provider<AddAuthLink>(
  (ref) => AddAuthLink(
    credentialsStream: ref
        .watch(authStorageProvider)
        .getAuthDataFromCache()
        .asStream()
        .concatWith([ref.watch(authRepositoryProvider).userChanges])
        .map(
          (user) => switch (user) {
            AuthUser(:final uid, :final hasuraUserId, :final idToken) =>
              AuthLinkCredentials(
                uid: uid,
                hasuraUserId: hasuraUserId,
                idToken: idToken,
              ),
            null => null,
          },
        ),
    url: ref.watch(secretsServiceProvider).hasuraServer,
  ),
);

final graphQLCacheStore = Provider<GqlKvStore>((ref) {
  final store = GqlKvStore(
    SyncKVStore.fromLoaded<Json>(GqlKvStore.storeName),
  );
  ref.read(userDataWiperProvider).register(store.reset);

  ref.onDispose(store.close);

  return store;
});
