import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/user_data_wiper.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

class LocalAuthService with WidgetsBindingObserver {
  static LocalAuthService get I =>
      globalProviderContainer.read(localAuthServiceProvider);

  static const Set<LocalAuthExceptionCode> _userOutcomeCodes = {
    LocalAuthExceptionCode.userCanceled,
    LocalAuthExceptionCode.systemCanceled,
    LocalAuthExceptionCode.timeout,
    LocalAuthExceptionCode.temporaryLockout,
    LocalAuthExceptionCode.biometricLockout,
    LocalAuthExceptionCode.userRequestedFallback,
  };

  final Duration timeToReauth;

  final CurrentPlatformService _currentPlatformService;

  final LocalAuthentication _localAuthPlugin;

  final NotificationsService _notificationsService;
  final LoggingService _loggingService;
  final AuthRepository authRepository;
  final Clock _clock;
  bool _shouldAuthenticate = false;

  final Set<AppRoute> _authenticatedRoutes = {};

  DateTime? _lastActiveAt;
  Completer<bool>? _localAuthCompleter;
  final StreamController<void> _refreshUI = StreamController.broadcast()
    ..add(null);

  bool get isAuthenticationInProgress =>
      !(_localAuthCompleter?.isCompleted ?? true);

  bool get shouldAuthenticate {
    if (_shouldAuthenticate) return true;
    if (_lastActiveAt case final lastActiveAt?) {
      return _clock.now().difference(lastActiveAt) >= timeToReauth;
    }

    return false;
  }

  Stream<void> get refreshUIStream => _refreshUI.stream;

  LocalAuthService({
    required this._localAuthPlugin,
    required UserDataWiper userDataWiper,
    required this.authRepository,
    this.timeToReauth = const Duration(seconds: 30),
    CurrentPlatformService? currentPlatformService,
    NotificationsService? notificationService,
    LoggingService? loggingService,
    Clock? clock,
  }) : _notificationsService = notificationService ?? NotificationsService.I,
       _loggingService = loggingService ?? LoggingService.I,
       _clock = clock ?? const Clock(),
       _currentPlatformService =
           currentPlatformService ?? CurrentPlatformService.I {
    userDataWiper.register(revokeAuthForAllRoutes);
    scheduleReauth();
    didChangeAppLifecycleState(
      WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  LocalAuthService.noInitialAuth({
    required this._localAuthPlugin,
    required UserDataWiper userDataWiper,
    required this.authRepository,
    this.timeToReauth = const Duration(seconds: 30),
    CurrentPlatformService? currentPlatformService,
    NotificationsService? notificationService,
    LoggingService? loggingService,
    Clock? clock,
  }) : _notificationsService = notificationService ?? NotificationsService.I,
       _loggingService = loggingService ?? LoggingService.I,
       _clock = clock ?? const Clock(),
       _currentPlatformService =
           currentPlatformService ?? CurrentPlatformService.I {
    userDataWiper.register(revokeAuthForAllRoutes);
    didChangeAppLifecycleState(
      WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  bool shouldAuthenticateForRoute(AppRoute route) =>
      !_authenticatedRoutes.contains(route);

  void revokeAuthForRoute(AppRoute route) => _authenticatedRoutes.remove(route);

  void revokeAuthForAllRoutes() => _authenticatedRoutes.clear();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final needsReauth = shouldAuthenticate;
      _lastActiveAt = null;
      if (needsReauth) {
        scheduleReauth();
        _refreshUI.add(null);
      }
    } else if (authRepository.isSignedIn && !shouldAuthenticate) {
      _lastActiveAt ??= _clock.now();
    }
  }

  void scheduleReauth() {
    _shouldAuthenticate = true;

    final notificationsService = _notificationsService;

    if (!notificationsService.isPaused) {
      notificationsService.pauseListeners();
    }
  }

  void resetAuthState({AppRoute? route}) {
    _shouldAuthenticate = false;
    _lastActiveAt = null;
    if (route != null) _authenticatedRoutes.add(route);

    _refreshUI.add(null);

    final notificationsService = _notificationsService;

    if (notificationsService.isPaused) {
      notificationsService.resumeListeners();
    }
  }

  Future<bool> canCheckBiometrics() async {
    try {
      return !kIsWeb &&
          await _localAuthPlugin.canCheckBiometrics &&
          await _localAuthPlugin.isDeviceSupported();
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> authenticate() async {
    if (_localAuthCompleter case final completer?) return completer.future;

    final localAuthPlugin = _localAuthPlugin;
    _localAuthCompleter = Completer<bool>();

    return localAuthPlugin
        .authenticate(
          localizedReason: 'برجاء التحقق للمتابعة',
          biometricOnly: !_currentPlatformService.isWindows,
          persistAcrossBackgrounding: true,
        )
        .then(
          (result) {
            _localAuthCompleter?.complete(result);
            _localAuthCompleter = null;

            return result;
          },
          onError: (Object error, StackTrace stackTrace) {
            _reportUnlessUserOutcome(error, stackTrace);
            _localAuthCompleter?.complete(false);
            _localAuthCompleter = null;

            return false;
          },
        );
  }

  void _reportUnlessUserOutcome(Object error, StackTrace stackTrace) {
    if (error
        case LocalAuthException(
          :final code,
        )
        when _userOutcomeCodes.contains(code)) {
      return;
    }

    unawaited(
      _loggingService.exception(
        LogRecord(
          moduleName: '$LocalAuthService',
          eventName: 'authenticate',
          error: error,
          stackTrace: stackTrace,
        ),
      ),
    );
  }

  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _refreshUI.close();
  }
}
