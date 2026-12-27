import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';

extension CoreApiExceptionUserMessage on CoreApiException {
  String get userMessage => switch (this) {
    CoreNetworkException() => t.notebook.error.noConnection,
    CoreUnauthenticatedException() ||
    CoreTokenExpiredException() => t.notebook.error.sessionEnded,
    CoreUserNotProvisionedException() => t.notebook.error.accountNotReady,
    CoreForbiddenException() => t.notebook.error.forbidden,
    CoreFeatureDisabledException() => t.notebook.error.featureDisabled,
    CoreNotFoundException() => t.notebook.error.notFound,
    CorePersonNotSyncedException() => t.notebook.error.personNotSynced,
    CoreConflictException() => t.notebook.error.conflict,
    CoreValidationException() => t.notebook.error.invalid,
    CoreRateLimitedException(:final retryAfterSeconds) =>
      t.notebook.error.rateLimited(seconds: retryAfterSeconds.inArabicDigits),
    CoreServerException(requestId: final requestId?) =>
      t.notebook.error.serverRequest(requestId: requestId),
    CoreServerException() => t.notebook.error.server,
  };
}
