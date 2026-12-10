import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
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
import 'fake_home_daily_data_repository.dart';
import 'home_database_fixture.dart';
import 'in_memory_user_preferences_service.dart';
import 'recording_share_service.dart';
import 'recording_user_persistence_service.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockLocalAuthService extends Mock implements LocalAuthService {}

class _MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

class _MockCoreSessionCubit extends MockCubit<CoreSessionState>
    implements CoreSessionCubit {}

class _MockOfflineMarksAtSignOut extends Mock
    implements OfflineMarksAtSignOut {}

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

  FakeHomeDailyDataRepository dailyData = FakeHomeDailyDataRepository();
  HomeDatabaseFixture database = HomeDatabaseFixture();
  AuthState authState = const AuthUnauthenticated();

  /// What the spiritual notebook knows of the servant's profile.
  SpiritualNotebookBootstrapState notebookBootstrap =
      const SpiritualNotebookBootstrapInitial();

  /// What it knows once asked to load; nothing new without it.
  SpiritualNotebookBootstrapState? notebookBootstrapOnLoad;

  /// How many marks kept offline the Core would not take at sign-out.
  int lostNotebookMarks = 0;
  bool isLocked = false;
  late KaiselRouterConfig<AppRoute> router;

  String get currentLocation => router.router.stack.last.routeName;

  Finder destinationOf(HomeTab tab) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byIcon(tab.icon),
  );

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
        MaterialApp.router(
          routerConfig: router,
          scaffoldMessengerKey: scaffoldMessengerKey,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('ar', 'EG')],
          theme: ThemingService.getDefault(
            isDarkOverride: false,
            greatFeastThemeOverride: false,
          ).copyWith(platform: TargetPlatform.android),
          debugShowCheckedModeBanner: false,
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

    final bootstrapStates = StreamController<SpiritualNotebookBootstrapState>();
    // Closing waits for a listener the fake clock never lets finish.
    addTearDown(() => unawaited(bootstrapStates.close()));
    final bootstrap = _MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      bootstrapStates.stream,
      initialState: notebookBootstrap,
    );
    when(
      () => bootstrap.load(force: any(named: 'force')),
    ).thenAnswer((_) async {
      if (notebookBootstrapOnLoad case final loaded?) {
        bootstrapStates.add(loaded);
      }
    });

    final coreSession = _MockCoreSessionCubit();
    whenListen(
      coreSession,
      const Stream<CoreSessionState>.empty(),
      initialState: CoreSessionReady(
        tokens: CoreSessionTokens(
          accessToken: 'access',
          refreshToken: 'refresh',
          expiresAt: outsideAnySeason,
          accountId: 'account',
          firebaseUid: 'uid',
        ),
      ),
    );
    when(coreSession.ensureSession).thenAnswer((_) async {});

    // The sign-out tells how many marks it lost only once it is done.
    int lostAtSignOut = 0;
    final marksAtSignOut = _MockOfflineMarksAtSignOut();
    when(() => marksAtSignOut.lostAtLastSignOut)
        .thenAnswer((_) => lostAtSignOut);

    final authRepository = _MockAuthRepository();
    when(
      () => authRepository.userChanges,
    ).thenAnswer((_) => const Stream.empty());
    when(
      authRepository.signOut,
    ).thenAnswer((_) async => lostAtSignOut = lostNotebookMarks);

    initGlobalProviderContainer([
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
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      coreSessionCubitProvider.overrideWithValue(coreSession),
      offlineMarksAtSignOutProvider.overrideWithValue(marksAtSignOut),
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
