import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/encryption/encryption_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/liturgy_season.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/local_auth/application/biometrics_auth_state.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/local_auth/domain/models/unlock_outcome.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BiometricsAuthCubit extends Cubit<BiometricsAuthState> {
  final LocalAuthService _localAuthService;
  final AuthRepository _authRepository;
  final AuthStorage _authStorage;
  final EncryptionService _encryptionService;
  final AnalyticsService _analyticsService;
  final LoggingService _loggingService;
  final AppRoute? next;

  BiometricsAuthCubit({
    LocalAuthService? localAuthService,
    AuthRepository? authRepository,
    AuthStorage? authStorage,
    EncryptionService? encryptionService,
    AnalyticsService? analyticsService,
    LoggingService? loggingService,
    this.next,
  }) : _localAuthService = localAuthService ?? LocalAuthService.I,
       _analyticsService = analyticsService ?? AnalyticsService.I,
       _loggingService = loggingService ?? LoggingService.I,
       _authRepository =
           authRepository ??
           globalProviderContainer.read(authRepositoryProvider),
       _authStorage = authStorage ?? AuthStorage.I,
       _encryptionService = encryptionService ?? EncryptionService.I,
       super(
         BiometricsAuthReady(
           canCheckBiometrics: false,
           imageAsset: switch (LiturgySeason.current) {
             LiturgySeason.holyWeek => 'assets/holyweek.jpeg',
             LiturgySeason.pentecost => 'assets/risen.jpg',
             _ => 'assets/logo.png',
           },
         ),
       );

  Future<void> initialize() async {
    bool canCheckBiometrics;
    try {
      canCheckBiometrics = await _localAuthService.canCheckBiometrics();
    } on Exception {
      return;
    }
    if (isClosed) return;

    emit(
      BiometricsAuthReady(
        canCheckBiometrics: canCheckBiometrics,
        imageAsset: state.imageAsset,
      ),
    );
  }

  Future<void> authenticateBiometrically({bool isAutoPrompted = false}) async {
    if (state is BiometricsAuthAuthenticating || isClosed) return;

    emit(
      BiometricsAuthAuthenticating(
        canCheckBiometrics: state.canCheckBiometrics,
        imageAsset: state.imageAsset,
      ),
    );
    bool authenticated;
    try {
      authenticated = await _localAuthService.authenticate();
    } on Exception catch (error, stackTrace) {
      _reportUnlockError('authenticateBiometrically', error, stackTrace);
      if (isClosed) return;

      _trackBiometricsUnlock(UnlockOutcome.failed, isAutoPrompted);
      _emitFailure();

      return;
    }
    if (isClosed) return;

    _trackBiometricsUnlock(
      authenticated ? UnlockOutcome.unlocked : UnlockOutcome.notAuthenticated,
      isAutoPrompted,
    );

    if (authenticated) {
      _localAuthService.resetAuthState(route: next);

      return;
    }

    _emitReady();
  }

  Future<void> submitPassword(String password) async {
    if (isClosed) return;

    emit(
      BiometricsAuthAuthenticating(
        canCheckBiometrics: state.canCheckBiometrics,
        imageAsset: state.imageAsset,
      ),
    );
    try {
      final email = _authRepository.currentUserEmail;
      if (email == null) {
        _trackPasswordUnlock(UnlockOutcome.failed);
        _emitFailure();

        return;
      }

      final storedPasswordHash = await _authStorage.getPasswordHash();
      final keyBytes = await _encryptionService.deriveKey(
        password: password,
        salt: email,
      );
      final authenticated = await _encryptionService.verifyPassword(
        passwordToVerify: password,
        keyBytes: keyBytes,
        storedPasswordHash: storedPasswordHash,
      );
      if (isClosed) return;

      _trackPasswordUnlock(
        authenticated ? UnlockOutcome.unlocked : UnlockOutcome.wrongPassword,
      );

      if (authenticated) {
        _localAuthService.resetAuthState(route: next);

        return;
      }

      emit(
        BiometricsAuthWrongPassword(
          canCheckBiometrics: state.canCheckBiometrics,
          imageAsset: state.imageAsset,
        ),
      );
    } on Exception catch (error, stackTrace) {
      _reportUnlockError('submitPassword', error, stackTrace);
      if (isClosed) return;

      _trackPasswordUnlock(UnlockOutcome.failed);
      _emitFailure();
    }
  }

  void clearError() {
    if (state is! BiometricsAuthWrongPassword &&
        state is! BiometricsAuthFailure) {
      return;
    }

    _emitReady();
  }

  void _reportUnlockError(
    String unlockMethod,
    Exception error,
    StackTrace stackTrace,
  ) => unawaited(
    _loggingService.exception(
      LogRecord(
        moduleName: '$BiometricsAuthCubit',
        eventName: unlockMethod,
        error: error,
        stackTrace: stackTrace,
      ),
    ),
  );

  void _trackBiometricsUnlock(UnlockOutcome outcome, bool isAutoPrompted) =>
      _analyticsService.track(
        BiometricsUnlockSubmit(
          outcome: outcome,
          isAutoPrompted: isAutoPrompted,
        ),
      );

  void _trackPasswordUnlock(UnlockOutcome outcome) => _analyticsService.track(
    PasswordUnlockSubmit(
      outcome: outcome,
      canCheckBiometrics: state.canCheckBiometrics,
    ),
  );

  void _emitReady() => emit(
    BiometricsAuthReady(
      canCheckBiometrics: state.canCheckBiometrics,
      imageAsset: state.imageAsset,
    ),
  );

  void _emitFailure() => emit(
    BiometricsAuthFailure(
      canCheckBiometrics: state.canCheckBiometrics,
      imageAsset: state.imageAsset,
    ),
  );
}
