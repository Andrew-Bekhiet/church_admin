import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/user_data_wiper.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../../../fakes/fake_logging_service.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockNotificationsService extends Mock implements NotificationsService {}

class _MockUserDataWiper extends Mock implements UserDataWiper {}

class _FailingLocalAuthPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements LocalAuthPlatform {
  final Exception failure;

  _FailingLocalAuthPlatform(this.failure);

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required Iterable<AuthMessages> authMessages,
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async => throw failure;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeLoggingService logging;

  setUp(() {
    logging = FakeLoggingService();
    final previousPlatform = LocalAuthPlatform.instance;
    addTearDown(() => LocalAuthPlatform.instance = previousPlatform);
  });

  Future<bool> unlockFailingWith(Exception failure) {
    LocalAuthPlatform.instance = _FailingLocalAuthPlatform(failure);
    final authRepository = _MockAuthRepository();
    when(() => authRepository.isSignedIn).thenReturn(true);
    final notifications = _MockNotificationsService();
    when(() => notifications.isPaused).thenReturn(false);
    final unit = LocalAuthService.noInitialAuth(
      localAuthPlugin: LocalAuthentication(),
      userDataWiper: _MockUserDataWiper(),
      authRepository: authRepository,
      notificationService: notifications,
      currentPlatformService: const CurrentPlatformService(),
      loggingService: logging,
    );
    addTearDown(unit.dispose);

    return unit.authenticate();
  }

  test('a biometric plugin error is reported with the stack', () async {
    final unavailable = PlatformException(code: 'unavailable');

    await unlockFailingWith(unavailable);

    expect(
      logging.reportedExceptions.single,
      isA<LogRecord>()
          .having((r) => r.error, 'error', unavailable)
          .having((r) => r.stackTrace, 'stackTrace', isNotNull),
    );
  });

  test('a biometric failure other than a dismissal is reported', () async {
    const noHardware = LocalAuthException(
      code: LocalAuthExceptionCode.noBiometricHardware,
    );

    await unlockFailingWith(noHardware);

    expect(
      logging.reportedExceptions.single,
      isA<LogRecord>().having((r) => r.error, 'error', noHardware),
    );
  });

  for (final userOutcome in [
    LocalAuthExceptionCode.userCanceled,
    LocalAuthExceptionCode.systemCanceled,
    LocalAuthExceptionCode.timeout,
    LocalAuthExceptionCode.temporaryLockout,
    LocalAuthExceptionCode.biometricLockout,
    LocalAuthExceptionCode.userRequestedFallback,
  ]) {
    test(
      'a biometric prompt ending in ${userOutcome.name} is not reported',
      () async {
        await unlockFailingWith(LocalAuthException(code: userOutcome));

        expect(logging.reportedExceptions, isEmpty);
      },
    );
  }
}
