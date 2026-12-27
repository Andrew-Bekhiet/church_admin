import 'dart:async';

import 'package:church_admin/src/app/church_admin_app.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/controllers/router_refresh_stream.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/areas_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/stores_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/streets_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/encryption/encryption_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/home/data/home_daily_data_repository.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/local_auth/presentation/screens/biometrics_auth_screen.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:church_admin/src/features/settings/domain/theme_choice.dart';
import 'package:church_admin/src/features/settings/presentation/screens/settings_screen.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rxdart/rxdart.dart';

import 'fakes/fake_feature_flags_repo.dart';
import 'features/home/support/fake_home_dao.dart';
import 'features/home/support/home_core_fixture.dart';
import 'features/home/support/recording_user_persistence_service.dart';
import 'test_provider_scope.dart';

void main() {
  late bool isReauthDue;
  late StreamController<void> reauthChanges;

  setUp(() {
    isReauthDue = false;
    reauthChanges = StreamController<void>.broadcast();

    final localAuthService = _MockLocalAuthService();
    when(() => localAuthService.shouldAuthenticate).thenAnswer(
      (_) => isReauthDue,
    );
    when(
      () => localAuthService.refreshUIStream,
    ).thenAnswer((_) => reauthChanges.stream);
    when(localAuthService.canCheckBiometrics).thenAnswer((_) async => false);

    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(_signedInAuthBloc()),
      localAuthServiceProvider.overrideWithValue(localAuthService),
      authRepositoryProvider.overrideWithValue(_authRepository()),
      authStorageProvider.overrideWithValue(_MockAuthStorage()),
      encryptionServiceProvider.overrideWithValue(_MockEncryptionService()),
      databaseServiceProvider.overrideWithValue(_databaseService()),
      homeDailyDataRepositoryProvider.overrideWithValue(
        _homeDailyDataRepository(),
      ),
      userPersistenceServiceProvider.overrideWithValue(
        RecordingUserPersistenceService(),
      ),
      loggingServiceProvider.overrideWithValue(_loggingService()),
      connectivityServiceProvider.overrideWithValue(_connectivityService()),
      notificationsServiceProvider.overrideWithValue(_notificationsService()),
      userPreferencesServiceProvider.overrideWithValue(_userPreferences()),
      themingServiceProvider.overrideWithValue(
        ThemingService.withInitialThemeata(
          initialTheme: ThemeData.light(),
          userPreferencesService: _userPreferences(),
        ),
      ),
      routerRefreshStreamProvider.overrideWithValue(
        RouterRefreshStream(reauthChanges.stream),
      ),
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      ...HomeCoreFixture().install(),
      packageInfoPluginProvider.overrideWith(
        (_) => PackageInfo(
          appName: 'church_admin',
          packageName: 'church_admin',
          version: '1.0.0',
          buildNumber: '1',
        ),
      ),
    ]);
  });

  tearDown(() async {
    resetGlobalProviderContainer();
    await reauthChanges.close();
  });

  testWidgets(
    'a page opened from home is hidden behind the lock screen once '
    're-authentication is due',
    (tester) async {
      final router = KaiselRouterConfig<AppRoute>(
        initial: const HomeScreenRoute(),
        builder: (context, route) => route.build(context),
      );
      addTearDown(router.dispose);
      tester.view
        ..physicalSize = const Size(1170, 2532)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(
        TestProviderScope.ofApp(
          child: TranslationProvider(
            child: ChurchAdminApp(
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pump();

      unawaited(router.router.push(const SettingsRoute()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      isReauthDue = true;
      reauthChanges.add(null);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(SettingsScreen).hitTestable(), findsNothing);
      expect(
        find.byKey(BiometricsAuthScreenKeys.passwordFieldKey).hitTestable(),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

AuthBloc _signedInAuthBloc() {
  final recordedBeyondAnySpiritDataAgeLimit = DateTime.utc(2100);
  const user = AuthUser(
    uid: 'uid',
    email: 'email',
    emailVerified: true,
    idToken: 'idToken',
    claims: {AuthUser.hasuraUserIdKey: 'hasura-user-id'},
  );
  final userData = User(
    uid: 'uid',
    name: 'name',
    permissions: const PermissionsSet.fromSet({UserPermission.approved}),
    person: Person(
      id: 'id',
      name: 'name',
      lastKodas: LastRecordedByInfo(
        time: recordedBeyondAnySpiritDataAgeLimit,
        recordedBy: 'uid',
      ),
      lastConfession: LastRecordedByInfo(
        time: recordedBeyondAnySpiritDataAgeLimit,
        recordedBy: 'uid',
      ),
    ),
  );
  final state = AuthAuthenticated(authUser: user, userData: userData);

  final authBloc = _MockAuthBloc();
  when(() => authBloc.state).thenReturn(state);
  when(() => authBloc.stream).thenAnswer((_) => const Stream.empty());
  when(() => authBloc.isSignedIn).thenReturn(true);
  when(
    () => authBloc.isSignedInStream,
  ).thenAnswer((_) => Stream.value(true));
  when(() => authBloc.currentUser).thenReturn(user);
  when(() => authBloc.currentUserData).thenReturn(userData);
  when(() => authBloc.userStream).thenAnswer((_) => Stream.value(user));
  when(
    () => authBloc.userDataStream,
  ).thenAnswer((_) => Stream.value(userData));

  return authBloc;
}

AuthRepository _authRepository() {
  final authRepository = _MockAuthRepository();
  when(
    () => authRepository.userChanges,
  ).thenAnswer((_) => const Stream.empty());

  return authRepository;
}

DatabaseService _databaseService() {
  final personsDAO = _MockPersonsDAO();
  when(
    () => personsDAO.streamAll(
      where: any(named: 'where'),
      orderBy: any(named: 'orderBy'),
    ),
  ).thenAnswer((_) => PaginatableStream.simple(factory: (_) async* {}));

  final servicesDAO = _MockServicesDAO();
  when(
    () => servicesDAO.streamAll(
      where: any(named: 'where'),
      orderBy: any(named: 'orderBy'),
    ),
  ).thenAnswer((_) => PaginatableStream.simple(factory: (_) async* {}));

  final databaseService = _MockDatabaseService();
  when(() => databaseService.persons).thenReturn(personsDAO);
  when(() => databaseService.services).thenReturn(servicesDAO);
  when(() => databaseService.areas).thenReturn(_MockAreasDAO());
  when(() => databaseService.streets).thenReturn(_MockStreetsDAO());
  when(() => databaseService.families).thenReturn(_MockFamiliesDAO());
  when(() => databaseService.stores).thenReturn(_MockStoresDAO());
  when(() => databaseService.home).thenReturn(FakeHomeDao());

  return databaseService;
}

HomeDailyDataRepository _homeDailyDataRepository() {
  final repository = _MockHomeDailyDataRepository();
  when(repository.getVerse).thenReturn('verse');
  when(repository.getTodaysSneksar).thenReturn('sneksar');
  when(repository.getSaying).thenReturn('saying');
  when(repository.getTodaysBirthdaysData).thenAnswer((_) async => []);

  return repository;
}

LoggingService _loggingService() {
  final loggingService = _MockLoggingService();
  when(() => loggingService.navigatorObservers).thenReturn([]);

  return loggingService;
}

ConnectivityService _connectivityService() {
  final connectivityService = _MockConnectivityService();
  when(
    () => connectivityService.connectivityStream,
  ).thenAnswer((_) => BehaviorSubject.seeded(true));

  return connectivityService;
}

NotificationsService _notificationsService() {
  final notificationsService = _MockNotificationsService();
  when(
    () => notificationsService.onNotificationTapStream,
  ).thenAnswer((_) => const Stream.empty());

  return notificationsService;
}

UserPreferencesService _userPreferences() {
  final userPreferences = _MockUserPreferencesService();
  when(() => userPreferences.themeChoice).thenReturn(ThemeChoice.light);
  when(() => userPreferences.greatFeastTheme).thenReturn(false);
  when(
    () => userPreferences.themePreferencesStream,
  ).thenAnswer((_) => const Stream.empty());

  return userPreferences;
}

class _MockAuthBloc extends Mock implements AuthBloc {}

class _MockLocalAuthService extends Mock implements LocalAuthService {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockAuthStorage extends Mock implements AuthStorage {}

class _MockEncryptionService extends Mock implements EncryptionService {}

class _MockDatabaseService extends Mock implements DatabaseService {}

class _MockPersonsDAO extends Mock implements PersonsDAO {}

class _MockServicesDAO extends Mock implements ServicesDAO {}

class _MockAreasDAO extends Mock implements AreasDAO {}

class _MockStreetsDAO extends Mock implements StreetsDAO {}

class _MockFamiliesDAO extends Mock implements FamiliesDAO {}

class _MockStoresDAO extends Mock implements StoresDAO {}

class _MockHomeDailyDataRepository extends Mock
    implements HomeDailyDataRepository {}

class _MockLoggingService extends Mock implements LoggingService {}

class _MockConnectivityService extends Mock implements ConnectivityService {}

class _MockNotificationsService extends Mock implements NotificationsService {}

class _MockUserPreferencesService extends Mock
    implements UserPreferencesService {}
