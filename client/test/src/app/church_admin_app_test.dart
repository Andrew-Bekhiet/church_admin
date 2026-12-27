import 'package:bloc_test/bloc_test.dart';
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
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_daily_data.dart';
import 'package:church_admin/src/features/home/domain/models/home_hero.dart';
import 'package:church_admin/src/features/home/utils/home_mode_tabs.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:church_admin/src/features/settings/domain/theme_preferences.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:mocktail/mocktail.dart' as mocktail;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rxdart_ext/not_replay_value_stream.dart';

import '../fakes/fake_feature_flags_repo.dart';
import '../features/home/support/home_core_fixture.dart';
import '../test_provider_scope.dart';
import 'church_admin_app_test.mocks.dart';

late ProviderContainer container;

@GenerateNiceMocks([
  MockSpec<LoggingService>(),
  MockSpec<AuthBloc>(),
  MockSpec<DatabaseService>(),
  MockSpec<UsersDAO>(),
  MockSpec<PersonsDAO>(),
  MockSpec<AreasDAO>(),
  MockSpec<ServicesDAO>(),
  MockSpec<LocalAuthService>(),
  MockSpec<ConnectivityService>(),
  MockSpec<NotificationsService>(),
  MockSpec<PackageInfo>(),
])
void main() {
  setUp(_setUp);

  tearDown(resetGlobalProviderContainer);

  testWidgets('the app uses the selected theme', (tester) async {
    final router = KaiselRouterConfig<AppRoute>(
      initial: const HomeScreenRoute(),
      builder: (context, route) => route.build(context),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      TestProviderScope.ofApp(
        child: TranslationProvider(
          child: ChurchAdminApp(routerConfig: router),
        ),
      ),
    );

    expect(
      tester.firstWidget<MaterialApp>(find.byType(MaterialApp)).theme,
      container.read(themingServiceProvider).theme,
    );

    container.read(themingServiceProvider).theme = ThemeData.dark();
    await tester.pumpAndSettle();

    expect(
      tester.firstWidget<MaterialApp>(find.byType(MaterialApp)).theme,
      container.read(themingServiceProvider).theme,
    );
  });

  testWidgets('losing connectivity shows a snack bar', (tester) async {
    final connectivityController = BehaviorSubject.seeded(true);
    addTearDown(connectivityController.close);

    when(
      container.read(connectivityServiceProvider).connectivityStream,
    ).thenAnswer((_) => connectivityController);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    final router = KaiselRouterConfig<AppRoute>(
      initial: const HomeScreenRoute(),
      builder: (context, route) => route.build(context),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      TestProviderScope.ofApp(
        child: TranslationProvider(
          child: ChurchAdminApp(routerConfig: router),
        ),
      ),
    );

    expect(find.byType(SnackBar), findsNothing);

    connectivityController.add(false);

    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
  });
}

Override _setUpAuthBloc() {
  final mock = MockAuthBloc();

  provideDummy<AuthState>(const AuthUnauthenticated());

  when(mock.isSignedIn).thenReturn(false);
  when(mock.userStream).thenAnswer((_) => BehaviorSubject.seeded(null));
  when(mock.state).thenReturn(const AuthUnauthenticated());

  return authBlocProvider.overrideWithValue(mock);
}

List<Override> _setUp() {
  final overrides = [
    _setUpAuthBloc(),
    _setUpUnlockedLocalAuthService(),
    _setUpLoggingService(),
    userPreferencesServiceProvider.overrideWithValue(
      FakeUserPreferencesService(),
    ),
    _setUpRouterRefreshStream(),
    _setUpThemingService(FakeUserPreferencesService()),
    _setUpDatabaseRepo(),
    _setUpConnectivityService(),
    _setUpNotificationsService(),
    _setUpHomeCubit(),
    packageInfoPluginProvider.overrideWith((_) => MockPackageInfo()),
    featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
    ...HomeCoreFixture().install(),
  ];

  container = initGlobalProviderContainer(overrides);

  return overrides;
}

Override _setUpUnlockedLocalAuthService() {
  final mock = MockLocalAuthService();

  when(mock.shouldAuthenticate).thenReturn(false);
  when(mock.refreshUIStream).thenAnswer((_) => const Stream.empty());

  return localAuthServiceProvider.overrideWithValue(mock);
}

Override _setUpConnectivityService() {
  final mock = MockConnectivityService();

  when(
    mock.connectivityStream,
  ).thenAnswer((_) => BehaviorSubject.seeded(false));

  return connectivityServiceProvider.overrideWithValue(mock);
}

Override _setUpNotificationsService() {
  final mock = MockNotificationsService();

  when(mock.onNotificationTapStream).thenAnswer((_) => const Stream.empty());

  return notificationsServiceProvider.overrideWithValue(mock);
}

Override _setUpDatabaseRepo() {
  final usersDAO = _setUpUsersDAO();
  final areasDAO = _setUpAreasDAO();
  final personsDAO = _setUpPersonsDAO();
  final servicesDAO = _setUpServiceDAO();

  final mockCADatabaseRepository = MockDatabaseService();
  when(mockCADatabaseRepository.users).thenReturn(usersDAO);
  when(mockCADatabaseRepository.areas).thenReturn(areasDAO);
  when(mockCADatabaseRepository.persons).thenReturn(personsDAO);
  when(mockCADatabaseRepository.services).thenReturn(servicesDAO);

  return databaseServiceProvider.overrideWithValue(mockCADatabaseRepository);
}

MockUsersDAO _setUpUsersDAO() {
  final usersDAO = MockUsersDAO();
  when(usersDAO.streamSingleById(id: anyNamed('id'))).thenAnswer((_) async* {});

  return usersDAO;
}

MockServicesDAO _setUpServiceDAO() {
  final servicesDAO = MockServicesDAO();
  when(servicesDAO.streamAll(searchQuery: anyNamed('searchQuery'))).thenAnswer(
    (_) => PaginatableStream.simple(factory: (_) async* {}),
  );

  return servicesDAO;
}

MockPersonsDAO _setUpPersonsDAO() {
  final personsDAO = MockPersonsDAO();
  when(personsDAO.streamAll(searchQuery: anyNamed('searchQuery'))).thenAnswer(
    (_) => PaginatableStream.simple(factory: (_) async* {}),
  );

  return personsDAO;
}

MockAreasDAO _setUpAreasDAO() {
  final areasDAO = MockAreasDAO();
  when(areasDAO.streamAll(searchQuery: anyNamed('searchQuery'))).thenAnswer(
    (_) => PaginatableStream.simple(factory: (_) async* {}),
  );

  return areasDAO;
}

Override _setUpThemingService(UserPreferencesService userPreferencesService) {
  return themingServiceProvider.overrideWithValue(
    ThemingService.withInitialThemeata(
      initialTheme: ThemeData.light(),
      userPreferencesService: userPreferencesService,
    ),
  );
}

Override _setUpRouterRefreshStream() {
  return routerRefreshStreamProvider.overrideWithValue(
    RouterRefreshStream(const Stream.empty()),
  );
}

Override _setUpLoggingService() {
  final mockLoggingService = MockLoggingService();
  when(
    mockLoggingService.navigatorObservers,
  ).thenReturn([NavigatorObserver()]);

  return loggingServiceProvider.overrideWithValue(mockLoggingService);
}

Override _setUpHomeCubit() {
  final mockHomeCubit = _MockHomeCubit();
  mocktail
      .when(() => mockHomeCubit.state)
      .thenReturn(
        HomeState(
          mode: HomeMode.sundaySchool,
          tabs: HomeMode.sundaySchool.tabs,
          currentTabIndex: 0,
          listTypes: const {},
          hero: HomeHero.forSeason(null),
          dailyData: const HomeDailyData(saying: '', verse: '', sneksar: ''),
        ),
      );

  return homeCubitProvider.overrideWithValue(mockHomeCubit);
}

class _MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

class FakeUserPreferencesService extends Fake
    implements UserPreferencesService {
  @override
  Stream<ThemePreferences> get themePreferencesStream => const Stream.empty();
}
