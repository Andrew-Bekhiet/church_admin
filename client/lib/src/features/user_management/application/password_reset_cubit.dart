import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/user_management/application/password_reset_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PasswordResetCubit extends Cubit<PasswordResetState> {
  final AuthRepository _authRepository;
  final AnalyticsService _analyticsService;

  PasswordResetCubit({
    AuthRepository? authRepository,
    AnalyticsService? analyticsService,
  }) : _authRepository =
           authRepository ??
           globalProviderContainer.read(
             authRepositoryProvider,
           ),
       _analyticsService = analyticsService ?? AnalyticsService.I,
       super(const PasswordResetIdle());

  Future<void> sendPasswordResetEmail(
    String email, {
    required String userId,
  }) async {
    emit(const PasswordResetSending());

    try {
      await _authRepository.sendPasswordResetEmail(email: email);

      _analyticsService.track(UserPasswordResetSend(userId, isSuccess: true));
      emit(PasswordResetSent(email: email));
    } catch (error, stackTrace) {
      _analyticsService.track(UserPasswordResetSend(userId, isSuccess: false));
      await LoggingService.I.exception(
        LogRecord(error: error, stackTrace: stackTrace),
      );

      emit(PasswordResetFailed(error: error));
    }
  }
}
