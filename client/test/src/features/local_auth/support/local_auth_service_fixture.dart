import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/user_data_wiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:mockito/mockito.dart';
import 'package:mocktail/mocktail.dart' as mocktail;
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../application/local_auth_service_test.mocks.dart';

abstract final class LocalAuthServiceFixture {
  static late ProviderContainer container;

  static void setUp() {
    final overrides = [
      setUpCANotificationsService(),
      setUpAuthRepository(),
    ];

    container = initGlobalProviderContainer(overrides);
  }

  static Override setUpCANotificationsService() {
    var isPaused = false;

    final mockCANotificationsService = MockNotificationsService();

    when(
      mockCANotificationsService.pauseListeners(),
    ).thenAnswer((_) => isPaused = true);
    when(
      mockCANotificationsService.resumeListeners(),
    ).thenAnswer((_) => isPaused = false);

    when(
      mockCANotificationsService.isPaused,
    ).thenAnswer((_) => isPaused);

    return notificationsServiceProvider.overrideWithValue(
      mockCANotificationsService,
    );
  }

  static Override setUpAuthRepository() {
    final auth = AuthRepositoryMock();

    mocktail.when(() => auth.isSignedIn).thenReturn(true);
    mocktail
        .when(() => auth.userChanges)
        .thenAnswer((_) => const Stream.empty());

    return authRepositoryProvider.overrideWithValue(auth);
  }
}

class MockLocalAuthPlatform extends LocalAuthPlatformMock
    with MockPlatformInterfaceMixin {}

final class MockUserDataWiper extends Mock implements UserDataWiper {}

class AuthRepositoryMock extends mocktail.Mock implements AuthRepository {}
