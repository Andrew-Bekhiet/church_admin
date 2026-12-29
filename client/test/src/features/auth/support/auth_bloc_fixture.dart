import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:rxdart/rxdart.dart';
import 'package:rxdart/subjects.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';
import '../application/bloc/auth_bloc_test.mocks.dart';

abstract final class AuthBlocFixture {
  static final initialUserData = User(
    uid: 'uid',
    name: 'Display Name',
    person: Person(id: 'id', name: 'name'),
    permissions: const PermissionsSet.fromSet({
      UserPermission.approved,
      UserPermission.manageAllUsers,
      UserPermission.readAllData,
      UserPermission.writeAllData,
      UserPermission.recordAllAttendance,
      UserPermission.recoverDeleted,
      UserPermission.exportAllData,
    }),
    photoUpdatedAt: DateTime.utc(2026, 12, 7),
    lastEdit: LastRecordedByInfo(
      time: DateTime.utc(2026, 12, 7),
      recordedBy: 'recordedBy',
    ),
  );

  static final farFutureTokenExpiry =
      DateTime.utc(2100).millisecondsSinceEpoch ~/ 1000;

  static final unclaimedAuthUser = AuthUser(
    uid: 'uid',
    email: 'email',
    emailVerified: true,
    idToken: 'idToken',
    claims: {
      'exp': farFutureTokenExpiry,
    },
  );

  static AuthUser initialAuthUser = AuthUser(
    uid: 'uid',
    email: 'email',
    emailVerified: true,
    idToken: 'idToken',
    claims: {
      'x-hasura-user-id': 'hasura-user-id',
      'exp': farFutureTokenExpiry,
    },
  );

  static late StreamController<AuthUser?> userChangesController;

  static late BehaviorSubject<bool> connectivityController;

  static late RecordingAnalyticsProvider analytics;

  static late FakeLoggingService logging;

  static MockFirebaseAuthRepository get authRepository =>
      globalProviderContainer.read(authRepositoryProvider)
          as MockFirebaseAuthRepository;

  static MockFunctionsService get functions =>
      globalProviderContainer.read(functionsServiceProvider)
          as MockFunctionsService;

  static Future<void> setUp() async {
    analytics = RecordingAnalyticsProvider();
    logging = FakeLoggingService();

    final overrides = [
      await setUpMockConnectivity(),
      await setUpMockAuthRepository(),
      await setUpMockDatabaseService(),
      await setUpMockAuthStorage(),
      await setUpMockFunctionsService(),
    ];

    initGlobalProviderContainer(overrides);
  }

  static AuthBloc createAuthBloc({
    bool noCachedUser = false,
    bool enableAccountClaimingByEmail = true,
  }) {
    return AuthBloc(
      connectivityStream: globalProviderContainer
          .read(connectivityServiceProvider)
          .connectivityStream,
      authRepository: globalProviderContainer.read(authRepositoryProvider),
      databaseService: globalProviderContainer.read(databaseServiceProvider),
      authStorage: globalProviderContainer.read(authStorageProvider),
      functionsService: globalProviderContainer.read(functionsServiceProvider),
      featureFlagsRepository: FakeFeatureFlagsRepo(
        enableAccountClaimingByEmail: enableAccountClaimingByEmail,
      ),
      analyticsService: AnalyticsService([analytics], logging),
      loggingService: logging,
      loadCachedUser: !noCachedUser,
    );
  }

  static Future<void> cacheExpiredAuthUser() async {
    final oldUser = initialAuthUser;
    addTearDown(() => initialAuthUser = oldUser);

    initialAuthUser = initialAuthUser.copyWith(
      claims: {...initialAuthUser.claims, 'exp': 0},
    );

    await AuthStorage.I.writeAuthDataToCache(initialAuthUser);
  }

  static Future<Override> setUpMockFunctionsService() async {
    final mock = MockFunctionsService();

    when(mock.tryClaimAccount()).thenAnswer((_) async => false);

    return functionsServiceProvider.overrideWithValue(mock);
  }

  static Future<Override> setUpMockConnectivity() async {
    final mock = MockConnectivityService();

    when(mock.isConnected()).thenAnswer((_) async => true);
    connectivityController = BehaviorSubject.seeded(true);
    final connectivityStream = connectivityController.stream;
    when(mock.connectivityStream).thenAnswer((_) => connectivityStream);
    addTearDown(() async => connectivityController.close());

    return connectivityServiceProvider.overrideWithValue(mock);
  }

  static Future<Override> setUpMockAuthStorage() async {
    final mock = MockAuthStorage();

    User? user = initialUserData;
    AuthUser? authUser = initialAuthUser;
    String? passwordHash = 'passwordHash';

    when(mock.clearAll()).thenAnswer((_) async {
      user = null;
      authUser = null;
      passwordHash = null;

      return;
    });
    when(
      mock.writeAuthDataToCache(captureAny),
    ).thenAnswer((i) async => authUser = i.positionalArguments[0]);
    when(
      mock.writeUserToCache(captureAny),
    ).thenAnswer((i) async => user = i.positionalArguments[0]);
    when(mock.writeSessionToCache(captureAny, captureAny))
        .thenAnswer((i) async {
          authUser = i.positionalArguments[0];
          user = i.positionalArguments[1];
        });
    when(mock.saveUserPasswordHash(captureAny, captureAny)).thenAnswer(
      (i) async => passwordHash =
          '${i.positionalArguments[0]}-hash-${i.positionalArguments[1]}',
    );
    when(mock.getAuthDataFromCache()).thenAnswer((_) async => authUser);
    when(mock.getUserFromCache()).thenAnswer((_) async => user);
    when(mock.getPasswordHash()).thenAnswer((_) async => passwordHash);

    return authStorageProvider.overrideWithValue(mock);
  }

  static Future<Override> setUpMockAuthRepository() async {
    userChangesController = StreamController<AuthUser?>.broadcast(sync: true);
    final controller = userChangesController;

    final mock = MockFirebaseAuthRepository();

    when(
      mock.signInWithEmailPassword(email: 'email', password: 'password'),
    ).thenAnswer((_) async => controller.add(initialAuthUser));
    when(
      mock.signUpWithEmailPassword(email: 'email', password: 'password'),
    ).thenAnswer((_) async => controller.add(initialAuthUser));

    when(mock.signOut()).thenAnswer((_) async => controller.add(null));
    when(mock.refreshToken()).thenAnswer(
      (_) async => controller.add(
        initialAuthUser.copyWith(
          idToken: 'refreshed',
          claims: {
            ...initialAuthUser.claims,
            'exp': farFutureTokenExpiry,
          },
        ),
      ),
    );
    when(mock.reload()).thenAnswer(
      (_) async =>
          controller.add(initialAuthUser.copyWith(idToken: 'reloaded')),
    );

    when(mock.userChanges).thenAnswer((_) => controller.stream);

    when(mock.dispose()).thenAnswer((_) => userChangesController.close());

    return authRepositoryProvider.overrideWithValue(mock);
  }

  static Future<Override> setUpMockDatabaseService() async {
    final mock = MockDatabaseService();
    final mockUsersDAO = MockUsersDAO();

    when(mock.users).thenReturn(mockUsersDAO);
    when(
      mockUsersDAO.streamSingleById(
        id: initialAuthUser.claims['x-hasura-user-id'],
        fullData: true,
      ),
    ).thenAnswer((_) => Stream.value(initialUserData));

    return databaseServiceProvider.overrideWithValue(mock);
  }
}
