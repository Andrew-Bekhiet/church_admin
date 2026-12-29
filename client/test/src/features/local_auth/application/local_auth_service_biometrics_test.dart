import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:mockito/mockito.dart';

import '../../../fakes/fake_logging_service.dart';
import '../support/local_auth_service_fixture.dart';

void main() {
  AuthRepository authRepository() =>
      LocalAuthServiceFixture.container.read(authRepositoryProvider);

  setUp(LocalAuthServiceFixture.setUp);

  tearDown(resetGlobalProviderContainer);

  group(
    'LocalAuthService =>',
    () {
      test(
        'biometrics are available only on a supported device',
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

          LocalAuthPlatform.instance = MockLocalAuthPlatform();

          when(
            LocalAuthPlatform.instance.deviceSupportsBiometrics(),
          ).thenAnswer((_) async => true);
          when(
            LocalAuthPlatform.instance.isDeviceSupported(),
          ).thenAnswer((_) async => true);

          await expectLater(
            unit.canCheckBiometrics(),
            completion(isTrue),
          );

          when(
            LocalAuthPlatform.instance.deviceSupportsBiometrics(),
          ).thenAnswer((_) async => true);
          when(
            LocalAuthPlatform.instance.isDeviceSupported(),
          ).thenAnswer((_) async => false);

          await expectLater(
            unit.canCheckBiometrics(),
            completion(isFalse),
          );

          when(
            LocalAuthPlatform.instance.deviceSupportsBiometrics(),
          ).thenAnswer((_) async => false);
          when(
            LocalAuthPlatform.instance.isDeviceSupported(),
          ).thenAnswer((_) async => true);

          await expectLater(
            unit.canCheckBiometrics(),
            completion(isFalse),
          );

          when(
            LocalAuthPlatform.instance.deviceSupportsBiometrics(),
          ).thenAnswer((_) async => false);
          when(
            LocalAuthPlatform.instance.isDeviceSupported(),
          ).thenAnswer((_) async => false);

          await expectLater(
            unit.canCheckBiometrics(),
            completion(isFalse),
          );
        },
      );

      test(
        'concurrent biometric requests share a successful result',
        () async {
          final authCompleter = Completer<bool>();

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

          LocalAuthPlatform.instance = MockLocalAuthPlatform();

          when(
            (LocalAuthPlatform.instance as MockLocalAuthPlatform).authenticate(
              authMessages: anyNamed('authMessages'),
              localizedReason: 'برجاء التحقق للمتابعة',
              options: anyNamed('options'),
            ),
          ).thenAnswer((_) async => authCompleter.future);

          final future1 = unit.authenticate();
          final future2 = unit.authenticate();
          final future3 = unit.authenticate();

          authCompleter.complete(true);

          final result1 = await future1;
          final result2 = await future2;
          final result3 = await future3;

          expect(result1, isTrue);
          expect(result1 && result2 && result3, isTrue);
        },
      );

      testWidgets(
        'concurrent biometric requests share a rejected result',
        (tester) async {
          final authCompleter = Completer<bool>();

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

          LocalAuthPlatform.instance = MockLocalAuthPlatform();

          when(
            (LocalAuthPlatform.instance as MockLocalAuthPlatform).authenticate(
              authMessages: anyNamed('authMessages'),
              localizedReason: 'برجاء التحقق للمتابعة',
              options: anyNamed('options'),
            ),
          ).thenAnswer((_) async => authCompleter.future);

          final future1 = unit.authenticate();
          final future2 = unit.authenticate();
          final future3 = unit.authenticate();

          authCompleter.complete(false);

          final result1 = await future1;
          final result2 = await future2;
          final result3 = await future3;

          expect(result1, isFalse);
          expect([result1, result2, result3], [isFalse, isFalse, isFalse]);

          await unit.dispose();
        },
      );

      test(
        'a canceled biometric prompt leaves authentication locked',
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

          LocalAuthPlatform.instance = MockLocalAuthPlatform();

          when(
            (LocalAuthPlatform.instance as MockLocalAuthPlatform).authenticate(
              authMessages: anyNamed('authMessages'),
              localizedReason: anyNamed('localizedReason'),
              options: anyNamed('options'),
            ),
          ).thenAnswer(
            (_) async => throw const LocalAuthException(
              code: LocalAuthExceptionCode.userCanceled,
            ),
          );

          final future1 = unit.authenticate();
          final future2 = unit.authenticate();
          final future3 = unit.authenticate();

          await expectLater(future1, completion(isFalse));
          await expectLater(future2, completion(isFalse));
          await expectLater(future3, completion(isFalse));
        },
      );

      test(
        'a biometric prompt can succeed after cancellation',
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

          LocalAuthPlatform.instance = MockLocalAuthPlatform();

          var shouldThrow = true;

          when(
            (LocalAuthPlatform.instance as MockLocalAuthPlatform).authenticate(
              authMessages: anyNamed('authMessages'),
              localizedReason: 'برجاء التحقق للمتابعة',
              options: anyNamed('options'),
            ),
          ).thenAnswer((_) async {
            if (shouldThrow) {
              throw const LocalAuthException(
                code: LocalAuthExceptionCode.userCanceled,
              );
            }

            return true;
          });

          await expectLater(unit.authenticate(), completion(isFalse));

          shouldThrow = false;

          await expectLater(unit.authenticate(), completion(isTrue));
        },
      );
    },
  );
}
