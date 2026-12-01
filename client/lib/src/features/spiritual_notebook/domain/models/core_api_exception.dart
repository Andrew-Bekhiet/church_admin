import 'package:church_admin/church_admin.dart';

sealed class CoreApiException implements Exception {
  final String code;
  final String message;
  final String? requestId;
  final int? statusCode;

  String get userMessage => switch (this) {
    CoreNetworkException() => 'مفيش اتصال بالإنترنت، جرّب تاني بعد شوية.',
    CoreUnauthenticatedException() ||
    CoreTokenExpiredException() => 'الجلسة انتهت، جرّب تسجّل دخول تاني.',
    CoreUserNotProvisionedException() => 'حسابك لسه بيتجهز في النوتة الروحية.',
    CoreForbiddenException() => 'ليست لديك صلاحية لتنفيذ العملية دي.',
    CoreFeatureDisabledException() => 'الميزة دي مش مفعّلة حالياً.',
    CoreNotFoundException() => 'العنصر المطلوب مش موجود.',
    CorePersonNotSyncedException() => 'بيانات المخدوم لسه بتتزامن، جرّب بعدين.',
    CoreConflictException() => 'العملية اتنفذت قبل كده أو فيها تعارض.',
    CoreValidationException() =>
      'البيانات المدخلة غير صحيحة، راجعها وجرّب تاني.',
    CoreRateLimitedException() => 'وصلت للحد المسموح، جرّب تاني بعد شوية.',
    CoreServerException() => 'حصلت مشكلة في الخادم، جرّب تاني بعد شوية.',
  };

  const CoreApiException({
    required this.code,
    required this.message,
    this.requestId,
    this.statusCode,
  });

  @override
  String toString() =>
      'CoreApiException($statusCode $code: $message, requestId: $requestId)';
}

final class CoreUnauthenticatedException extends CoreApiException {
  const CoreUnauthenticatedException({
    required super.message,
    super.code = 'unauthenticated',
    super.requestId,
    super.statusCode = 401,
  });
}

final class CoreTokenExpiredException extends CoreApiException {
  const CoreTokenExpiredException({
    required super.message,
    super.code = 'token_expired',
    super.requestId,
    super.statusCode = 401,
  });
}

final class CoreUserNotProvisionedException extends CoreApiException {
  const CoreUserNotProvisionedException({
    required super.message,
    super.code = 'user_not_provisioned',
    super.requestId,
    super.statusCode = 403,
  });
}

final class CoreForbiddenException extends CoreApiException {
  const CoreForbiddenException({
    required super.message,
    super.code = 'forbidden',
    super.requestId,
    super.statusCode = 403,
  });
}

final class CoreFeatureDisabledException extends CoreApiException {
  const CoreFeatureDisabledException({
    required super.message,
    super.code = 'feature_disabled',
    super.requestId,
    super.statusCode = 403,
  });
}

final class CoreNotFoundException extends CoreApiException {
  const CoreNotFoundException({
    required super.message,
    super.code = 'not_found',
    super.requestId,
    super.statusCode = 404,
  });
}

final class CorePersonNotSyncedException extends CoreApiException {
  const CorePersonNotSyncedException({
    required super.message,
    super.code = 'person_not_synced',
    super.requestId,
    super.statusCode = 404,
  });
}

final class CoreConflictException extends CoreApiException {
  const CoreConflictException({
    required super.message,
    super.code = 'conflict',
    super.requestId,
    super.statusCode = 409,
  });
}

final class CoreValidationException extends CoreApiException {
  final List<CoreFieldError> fields;

  const CoreValidationException({
    required this.fields,
    required super.message,
    super.code = 'validation_failed',
    super.requestId,
    super.statusCode = 422,
  });
}

final class CoreRateLimitedException extends CoreApiException {
  final int retryAfterSeconds;

  const CoreRateLimitedException({
    required this.retryAfterSeconds,
    required super.message,
    super.code = 'rate_limited',
    super.requestId,
    super.statusCode = 429,
  });
}

final class CoreServerException extends CoreApiException {
  const CoreServerException({
    required super.code,
    required super.message,
    super.requestId,
    super.statusCode,
  });
}

final class CoreNetworkException extends CoreApiException {
  const CoreNetworkException({
    required super.message,
    super.code = 'network_error',
    super.requestId,
    super.statusCode,
  });
}
