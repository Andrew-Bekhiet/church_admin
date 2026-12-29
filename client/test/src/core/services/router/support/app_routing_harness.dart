import 'dart:async';

import 'package:church_admin/src/app/church_admin_app.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/encryption/encryption_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/app_router.dart';
import 'package:church_admin/src/core/services/router/route_guard_inputs.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/data/repos/user_data_wiper.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/local_auth/presentation/screens/biometrics_auth_screen.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart' hide Notification;
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../features/home/support/home_core_fixture.dart';
import '../../../../test_provider_scope.dart';
import 'adjustable_feature_flags_repo.dart';
import 'screen_dependency_stubs.dart';

class AppRoutingHarness {
  static final _recordedBeyondAnySpiritDataAgeLimit = DateTime.utc(2100);
  static const String localPassword = 'local-password';
  static const Size _phoneSize = Size(720, 1600);
  static const double _phonePixelRatio = 1;
  static const int _settleFrames = 5;
  static const Duration _settleFrameDuration = Duration(milliseconds: 300);

  final AdjustableFeatureFlagsRepo featureFlags = AdjustableFeatureFlagsRepo();
  final StreamController<Notification> _notificationTaps =
      StreamController.broadcast();
  final StreamController<AuthState> _authStates = StreamController.broadcast();
  final _MockLocalAuthentication _localAuthPlugin = _MockLocalAuthentication();

  late LocalAuthService localAuth;
  late KaiselRouterConfig<AppRoute> router;
  bool locksOnStart = false;

  /// Laid over the harness's own before it pumps.
  List<Override> extraOverrides = const [];

  /// Off where [extraOverrides] puts its own Core behind the screens.
  bool withHomeCore = true;
  bool withUrls = false;
  final List<String> reportedAddresses = [];
  AuthState _authState = const AuthUnauthenticated();

  static User approvedUser({
    Set<UserPermission> permissions = const {},
    bool spiritDataUpToDate = true,
  }) {
    final lastRecorded = LastRecordedByInfo(
      time: _recordedBeyondAnySpiritDataAgeLimit,
      recordedBy: 'uid',
    );

    return User(
      uid: 'uid',
      name: 'name',
      permissions: PermissionsSet.fromSet({
        UserPermission.approved,
        ...permissions,
      }),
      person: Person(
        id: 'person-id',
        name: 'name',
        lastKodas: spiritDataUpToDate ? lastRecorded : null,
        lastConfession: spiritDataUpToDate ? lastRecorded : null,
      ),
    );
  }

  void signIn(User user, {bool emailVerified = true}) => _changeAuthState(
    AuthAuthenticated(
      authUser: AuthUser(
        uid: user.uid,
        email: 'user@example.com',
        emailVerified: emailVerified,
        idToken: 'token',
        claims: const {AuthUser.hasuraUserIdKey: 'hasura-user-id'},
      ),
      userData: user,
    ),
  );

  void signOut() => _changeAuthState(const AuthUnauthenticated());

  Future<void> pump(WidgetTester tester) async {
    await pumpFirstFrame(tester);
    await settle(tester);
  }

  Future<void> pumpFirstFrame(WidgetTester tester) async {
    tester.view
      ..physicalSize = _phoneSize
      ..devicePixelRatio = _phonePixelRatio;
    addTearDown(tester.view.reset);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final container = _installProviders();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        if (call.method == 'routeInformationUpdated') {
          reportedAddresses.add((call.arguments as Map)['uri'] as String);
        }

        return null;
      },
    );
    router = AppRouter.create(
      guardInputs: container.read(RouteGuardInputs.provider),
      reevaluateOn: container.read(routerRefreshStreamProvider),
      loggingService: container.read(loggingServiceProvider),
      analyticsService: container.read(analyticsServiceProvider),
      withUrls: withUrls,
    );
    addTearDown(_tearDown);

    await tester.pumpWidget(
      TestProviderScope.ofApp(
        child: TranslationProvider(
          child: ChurchAdminApp(routerConfig: router),
        ),
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var frame = 0; frame < _settleFrames; frame++) {
      await tester.pump(_settleFrameDuration);
    }
  }

  Future<void> open(WidgetTester tester, AppRoute route) async {
    unawaited(router.router.push(route));
    await settle(tester);
  }

  Future<void> openPlatformLink(WidgetTester tester, String link) async {
    await tester.binding.handlePushRoute(link);
    await settle(tester);
  }

  Future<void> tapNotification(
    WidgetTester tester,
    Notification notification,
  ) async {
    _notificationTaps.add(notification);
    await tester.pump();
    tester.binding.scheduleFrame();
    await settle(tester);
  }

  Future<void> tapBackButton(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton).hitTestable());
    await settle(tester);
  }

  Future<void> popScreenAsRemoteConfigChanges(WidgetTester tester) async {
    router.navigator?.pop();
    featureFlags.publishConfigChange();
    await settle(tester);
  }

  Future<void> pressSystemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }

  Future<void> unlockWithPassword(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(BiometricsAuthScreenKeys.passwordFieldKey),
      localPassword,
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
  }

  void _changeAuthState(AuthState state) {
    _authState = state;
    _authStates.add(state);
  }

  ProviderContainer _installProviders() {
    final authRepository = _MockAuthRepository();
    when(() => authRepository.isSignedIn).thenAnswer(
      (_) => _authState is AuthAuthenticated,
    );
    when(() => authRepository.currentUserEmail).thenReturn('user@example.com');
    when(
      () => authRepository.userChanges,
    ).thenAnswer((_) => const Stream.empty());

    final notificationsService = _MockNotificationsService();
    when(() => notificationsService.isPaused).thenReturn(false);
    when(
      () => notificationsService.onNotificationTapStream,
    ).thenAnswer((_) => _notificationTaps.stream);

    when(() => _localAuthPlugin.canCheckBiometrics).thenAnswer((_) async {
      return false;
    });
    when(_localAuthPlugin.isDeviceSupported).thenAnswer((_) async => false);

    final container = initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(_authBloc()),
      authRepositoryProvider.overrideWithValue(authRepository),
      authStorageProvider.overrideWithValue(_authStorage()),
      encryptionServiceProvider.overrideWithValue(_encryptionService()),
      localAuthServiceProvider.overrideWith(
        (ref) => locksOnStart
            ? LocalAuthService(
                localAuthPlugin: _localAuthPlugin,
                userDataWiper: _MockUserDataWiper(),
                authRepository: authRepository,
                notificationService: notificationsService,
                loggingService: ref.watch(loggingServiceProvider),
                currentPlatformService: const CurrentPlatformService(),
              )
            : LocalAuthService.noInitialAuth(
                localAuthPlugin: _localAuthPlugin,
                userDataWiper: _MockUserDataWiper(),
                authRepository: authRepository,
                notificationService: notificationsService,
                loggingService: ref.watch(loggingServiceProvider),
                currentPlatformService: const CurrentPlatformService(),
              ),
      ),
      notificationsServiceProvider.overrideWithValue(notificationsService),
      featureFlagsRepoProvider.overrideWithValue(featureFlags),
      loggingServiceProvider.overrideWithValue(
        ScreenDependencyStubs.loggingService(),
      ),
      connectivityServiceProvider.overrideWithValue(
        ScreenDependencyStubs.connectivityService(),
      ),
      userPreferencesServiceProvider.overrideWithValue(
        ScreenDependencyStubs.userPreferences(),
      ),
      themingServiceProvider.overrideWithValue(
        ThemingService.withInitialThemeata(
          initialTheme: ThemeData.light(),
          userPreferencesService: ScreenDependencyStubs.userPreferences(),
        ),
      ),
      databaseServiceProvider.overrideWithValue(
        ScreenDependencyStubs.databaseService(),
      ),
      homeCubitProvider.overrideWithValue(ScreenDependencyStubs.homeCubit()),
      if (withHomeCore) ...HomeCoreFixture().install(),
      ...extraOverrides,
      viewableObjectServiceProvider.overrideWith(
        (_) => ViewableObjectService(router: router.router),
      ),
      packageInfoPluginProvider.overrideWith(
        (_) => PackageInfo(
          appName: 'church_admin',
          packageName: 'church_admin',
          version: '1.0.0',
          buildNumber: '1',
        ),
      ),
    ]);
    localAuth = container.read(localAuthServiceProvider);

    return container;
  }

  AuthBloc _authBloc() {
    final authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenAnswer((_) => _authState);
    when(() => authBloc.stream).thenAnswer((_) => _authStates.stream);
    when(() => authBloc.isSignedIn).thenAnswer(
      (_) => _authState.unwrapped is AuthAuthenticated,
    );
    when(() => authBloc.currentUser).thenAnswer(
      (_) => switch (_authState.unwrapped) {
        AuthAuthenticated(:final authUser) => authUser,
        _ => null,
      },
    );
    when(() => authBloc.currentUserData).thenAnswer(
      (_) => switch (_authState.unwrapped) {
        AuthAuthenticated(:final userData) => userData,
        _ => null,
      },
    );
    when(() => authBloc.isSignedInStream).thenAnswer(
      (_) => _authStates.stream
          .map((state) => state.unwrapped is AuthAuthenticated)
          .startWith(authBloc.isSignedIn),
    );
    when(() => authBloc.userStream).thenAnswer(
      (_) => BehaviorSubject.seeded(authBloc.currentUser),
    );
    when(() => authBloc.userDataStream).thenAnswer(
      (_) => BehaviorSubject.seeded(authBloc.currentUserData),
    );

    return authBloc;
  }

  AuthStorage _authStorage() {
    final authStorage = _MockAuthStorage();
    when(authStorage.getPasswordHash).thenAnswer((_) async => 'hash');

    return authStorage;
  }

  EncryptionService _encryptionService() {
    registerFallbackValue(Uint8List(0));
    final encryptionService = _MockEncryptionService();
    when(
      () => encryptionService.deriveKey(
        password: any(named: 'password'),
        salt: any(named: 'salt'),
      ),
    ).thenAnswer((_) async => Uint8List(0));
    when(
      () => encryptionService.verifyPassword(
        passwordToVerify: any(named: 'passwordToVerify'),
        keyBytes: any(named: 'keyBytes'),
        storedPasswordHash: any(named: 'storedPasswordHash'),
      ),
    ).thenAnswer(
      (invocation) async =>
          invocation.namedArguments[#passwordToVerify] == localPassword,
    );

    return encryptionService;
  }

  Future<void> _tearDown() async {
    imageCache
      ..clear()
      ..clearLiveImages();
    router.dispose();
    await localAuth.dispose();
    resetGlobalProviderContainer();
    await featureFlags.close();
    await _notificationTaps.close();
    await _authStates.close();
  }
}

class _MockAuthBloc extends Mock implements AuthBloc {}

class _MockLocalAuthentication extends Mock implements LocalAuthentication {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockAuthStorage extends Mock implements AuthStorage {}

class _MockEncryptionService extends Mock implements EncryptionService {}

class _MockUserDataWiper extends Mock implements UserDataWiper {}

class _MockNotificationsService extends Mock implements NotificationsService {}
