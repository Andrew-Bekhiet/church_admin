import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:mockito/annotations.dart';

import '../../../fakes/fake_logging_service.dart';
import '../support/local_auth_service_fixture.dart';

@GenerateNiceMocks(
  [
    MockSpec<NotificationsService>(),
    MockSpec<AuthBloc>(),
    MockSpec<AuthStorage>(),
    MockSpec<LocalAuthPlatform>(as: #LocalAuthPlatformMock),
  ],
)
void main() {
  AuthRepository authRepository() =>
      LocalAuthServiceFixture.container.read(authRepositoryProvider);

  setUp(LocalAuthServiceFixture.setUp);

  tearDown(resetGlobalProviderContainer);

  group(
    'LocalAuthService =>',
    () {
      test(
        'local auth without an initial challenge starts unlocked',
        () async {
          final unit = LocalAuthService.noInitialAuth(
            localAuthPlugin: LocalAuthServiceFixture.container.read(
              localAuthPluginProvider,
            ),
            userDataWiper: MockUserDataWiper(),
            authRepository: authRepository(),
            notificationService: LocalAuthServiceFixture.container.read(
              notificationsServiceProvider,
            ),
            loggingService: FakeLoggingService(),
            currentPlatformService: const CurrentPlatformService(),
          );

          addTearDown(unit.dispose);

          expect(unit.shouldAuthenticate, isFalse);
          expect(
            LocalAuthServiceFixture.container
                .read(notificationsServiceProvider)
                .isPaused,
            isFalse,
          );
        },
      );

      test(
        'local auth with an initial challenge starts locked',
        () async {
          final unit = LocalAuthServiceFixture.container.read(
            localAuthServiceProvider,
          );
          addTearDown(unit.dispose);

          expect(unit.shouldAuthenticate, isTrue);
          expect(
            LocalAuthServiceFixture.container
                .read(notificationsServiceProvider)
                .isPaused,
            isTrue,
          );
        },
      );

      group('Auth for route', () {
        late LocalAuthService unit;

        setUp(() {
          unit = LocalAuthService.noInitialAuth(
            localAuthPlugin: LocalAuthServiceFixture.container.read(
              localAuthPluginProvider,
            ),
            userDataWiper: MockUserDataWiper(),
            authRepository: authRepository(),
            notificationService: LocalAuthServiceFixture.container.read(
              notificationsServiceProvider,
            ),
            loggingService: FakeLoggingService(),
            currentPlatformService: const CurrentPlatformService(),
          );
          addTearDown(unit.dispose);
        });

        test('an ungranted route requires authentication', () {
          unit.resetAuthState();

          expect(
            unit.shouldAuthenticateForRoute(const SettingsRoute()),
            isTrue,
          );
        });

        test('a granted route remains accessible across repeated checks', () {
          unit.resetAuthState(route: const SettingsRoute());

          expect(
            unit.shouldAuthenticateForRoute(const SettingsRoute()),
            isFalse,
          );
          expect(
            unit.shouldAuthenticateForRoute(const SettingsRoute()),
            isFalse,
          );
        });

        test('granting one route leaves other routes locked', () {
          unit.resetAuthState(route: const SettingsRoute());

          expect(
            unit.shouldAuthenticateForRoute(const VisitsMapRoute()),
            isTrue,
          );
        });

        test('revoking a route requires authentication again', () {
          unit
            ..resetAuthState(route: const SettingsRoute())
            ..revokeAuthForRoute(const SettingsRoute());

          expect(
            unit.shouldAuthenticateForRoute(const SettingsRoute()),
            isTrue,
          );
        });

        test('scheduling reauthentication preserves route grants', () {
          unit
            ..resetAuthState(route: const SettingsRoute())
            ..scheduleReauth();

          expect(
            unit.shouldAuthenticateForRoute(const SettingsRoute()),
            isFalse,
          );
        });
      });

      testWidgets(
        'resetting authentication unlocks access and resumes notifications',
        (tester) async {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );

          final unit = LocalAuthServiceFixture.container.read(
            localAuthServiceProvider,
          );

          addTearDown(unit.dispose);

          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.paused,
          );

          expect(unit.shouldAuthenticate, isTrue);

          await tester.pump(const Duration(seconds: 30));

          expect(
            unit.shouldAuthenticate,
            isTrue,
          );

          expect(unit.refreshUIStream, emits(null));

          unit.resetAuthState();

          expect(unit.shouldAuthenticate, isFalse);

          expect(
            LocalAuthServiceFixture.container
                .read(notificationsServiceProvider)
                .isPaused,
            isFalse,
          );
        },
      );
    },
  );
}
