import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/app_typography.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:church_admin/src/features/home/presentation/screens/home_screen.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_bottom_navbar.dart';
import 'package:church_admin/src/features/home/utils/home_mode_tabs.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_auth_bloc.dart';
import '../../../fakes/mock_image_url_cache_service.dart';
import '../../../fakes/recording_analytics_provider.dart';
import '../../../test_provider_scope.dart';
import 'fake_home_daily_data_repository.dart';
import 'home_core_fixture.dart';
import 'home_database_fixture.dart';
import 'in_memory_user_preferences_service.dart';
import 'recording_share_service.dart';
import 'recording_user_persistence_service.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockLocalAuthService extends Mock implements LocalAuthService {}

class _MockConnectivityService extends Mock implements ConnectivityService {}

class HomeScreenHarness {
  static const Map<String, List<String>> _appFonts = {
    AppTypography.cairo: ['assets/fonts/Cairo-VariableFont.ttf'],
    AppTypography.elMessiri: ['assets/fonts/ElMessiri-VariableFont.ttf'],
    AppTypography.amiri: [
      'assets/fonts/Amiri-Regular.ttf',
      'assets/fonts/Amiri-Bold.ttf',
    ],
  };

  static final DateTime outsideAnySeason = DateTime(2026, 7);
  static const int _disposalRounds = 5;

  final InMemoryUserPreferencesService preferences =
      InMemoryUserPreferencesService(lastHomeMode: HomeMode.sundaySchool);
  final RecordingUserPersistenceService persistence =
      RecordingUserPersistenceService();
  final RecordingShareService share = RecordingShareService();
  final RecordingAnalyticsProvider analytics = RecordingAnalyticsProvider();
  final List<Object?> advancedSearchExtras = [];

  /// The Khen Etfi Core behind the home's notebook and class cards.
  final HomeCoreFixture core = HomeCoreFixture();

  late ProviderContainer container;
  FakeHomeDailyDataRepository dailyData = FakeHomeDailyDataRepository();
  HomeDatabaseFixture database = HomeDatabaseFixture();
  AuthState authState = const AuthUnauthenticated();
  FakeFeatureFlagsRepo featureFlags = FakeFeatureFlagsRepo();
  bool isLocked = false;

  /// Asks for reduced motion, which keeps the notebook card's tree still so
  /// the home can settle.
  bool reduceMotion = false;
  late KaiselRouterConfig<AppRoute> router;

  String get currentLocation => router.router.stack.last.routeName;

  Finder destinationOf(HomeTab tab) =>
      find.byKey(HomeBottomNavBarKeys.destinationFor(tab));

  int selectedIndexOf(WidgetTester tester) {
    return tester
        .widget<NavigationBar>(find.byType(NavigationBar))
        .selectedIndex;
  }

  int indexOfTab(HomeMode mode, HomeTab tab) => mode.tabs.indexOf(tab);

  Future<void> selectTab(WidgetTester tester, HomeTab tab) async {
    await tester.tap(destinationOf(tab));
    await tester.pumpAndSettle();
  }

  void signInAs(User user) {
    authState = AuthAuthenticated(
      authUser: AuthUser(
        uid: user.uid,
        email: 'user@example.com',
        emailVerified: true,
        idToken: 'token',
      ),
      userData: user,
    );
  }

  Future<void> openDrawer(WidgetTester tester) async {
    final scaffold = find.descendant(
      of: find.byType(HomeScreen),
      matching: find.byType(Scaffold),
    );
    tester.state<ScaffoldState>(scaffold.first).openDrawer();
    await tester.pumpAndSettle();
  }

  Future<void> pump(WidgetTester tester, {bool settle = true}) async {
    await tester.runAsync(_loadAppFonts);
    tester.view
      ..physicalSize = const Size(720, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    _installProviders();
    router = KaiselRouterConfig<AppRoute>(
      initial: const HomeScreenRoute(),
      builder: (context, route) => switch (route) {
        AdvancedSearchRoute() => const Scaffold(body: Text('advanced search')),
        EditAreaRoute() => const Scaffold(body: Text('edit area')),
        ServantNotebookRoute() => const Scaffold(body: Text('notebook')),
        ServantClassRoute() => const Scaffold(body: Text('class')),
        _ => route.build(context),
      },
      onTransition: (from, to) => advancedSearchExtras.addAll(
        to
            .whereNot(from.contains)
            .whereType<AdvancedSearchRoute>()
            .map(
              (route) => route.initialQuery,
            ),
      ),
    );
    addTearDown(router.dispose);

    await withClock(
      Clock.fixed(outsideAnySeason),
      () => tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp.router(
              routerConfig: router,
              scaffoldMessengerKey: scaffoldMessengerKey,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: const [Locale('ar', 'EG')],
              theme: ThemingService.getDefault(
                isDark: false,
                greatFeastTheme: false,
              ).copyWith(platform: TargetPlatform.android),
              debugShowCheckedModeBanner: false,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reduceMotion),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  Future<void> openSheet(WidgetTester tester, Key cardKey) async {
    await pump(tester);
    await openSummarySection(tester, cardKey);
  }

  Future<void> openSummarySection(WidgetTester tester, Key sectionKey) async {
    await tester.ensureVisible(find.byKey(sectionKey));
    await tester.tap(find.byKey(sectionKey));
    await tester.pumpAndSettle();
  }

  void moveAppToBackground(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  void returnAppToInactive(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  void resumeApp(WidgetTester tester) {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    resetGlobalProviderContainer();
    await tester.pump();
  }

  Future<void> finishAsyncDisposal(WidgetTester tester) async {
    for (var round = 0; round < _disposalRounds; round++) {
      await tester.pump();
      await tester.runAsync(pumpEventQueue);
    }
  }

  Future<void> _loadAppFonts() async {
    for (final font in _appFonts.entries) {
      final loader = FontLoader(font.key);
      for (final asset in font.value) {
        loader.addFont(rootBundle.load(asset));
      }
      await loader.load();
    }
  }

  void _installProviders() {
    final authBloc = MockAuthBloc();
    when(() => authBloc.userDataStream).thenAnswer(
      (_) => Stream.value(switch (authState) {
        AuthAuthenticated(:final userData) => userData,
        _ => null,
      }),
    );
    when(() => authBloc.state).thenAnswer((_) => authState);
    when(() => authBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => authBloc.isSignedIn).thenReturn(true);
    when(
      () => authBloc.isSignedInStream,
    ).thenAnswer((_) => Stream.value(true));

    final localAuthService = _MockLocalAuthService();
    when(() => localAuthService.shouldAuthenticate).thenAnswer((_) => isLocked);
    when(
      () => localAuthService.refreshUIStream,
    ).thenAnswer((_) => const Stream.empty());
    when(localAuthService.canCheckBiometrics).thenAnswer((_) async => false);

    final connectivity = _MockConnectivityService();
    when(
      () => connectivity.connectivityStream,
    ).thenAnswer((_) => core.network.stream);

    final authRepository = _MockAuthRepository();
    when(
      () => authRepository.userChanges,
    ).thenAnswer((_) => const Stream.empty());
    when(authRepository.signOut).thenAnswer((_) => core.sendMarksAtSignOut());

    container = initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      authRepositoryProvider.overrideWithValue(authRepository),
      databaseServiceProvider.overrideWithValue(database.service),
      homeDailyDataRepositoryProvider.overrideWithValue(dailyData),
      localAuthServiceProvider.overrideWithValue(localAuthService),
      userPersistenceServiceProvider.overrideWithValue(persistence),
      userPreferencesServiceProvider.overrideWithValue(preferences),
      shareServiceProvider.overrideWithValue(share),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([analytics], FakeLoggingService()),
      ),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
      featureFlagsRepoProvider.overrideWithValue(featureFlags),
      connectivityServiceProvider.overrideWithValue(connectivity),
      ...core.install(),
      packageInfoPluginProvider.overrideWith(
        (_) => PackageInfo(
          appName: 'church_admin',
          packageName: 'church_admin',
          version: '1.0.0',
          buildNumber: '1',
        ),
      ),
    ]);
  }
}
