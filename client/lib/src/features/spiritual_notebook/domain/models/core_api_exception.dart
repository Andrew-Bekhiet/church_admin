import 'package:church_admin/church_admin.dart';

sealed class CoreApiException implements Exception {
  final String code;
  final String message;
  final String? requestId;
  final int? statusCode;

  bool get isTransient => false;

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
    super.requestId,
    super.statusCode = 401,
  }) : super(code: 'unauthenticated');
}

final class CoreTokenExpiredException extends CoreApiException {
  const CoreTokenExpiredException({
    required super.message,
    super.requestId,
    super.statusCode = 401,
  }) : super(code: 'token_expired');
}

final class CoreUserNotProvisionedException extends CoreApiException {
  const CoreUserNotProvisionedException({
    required super.message,
    super.requestId,
    super.statusCode = 403,
  }) : super(code: 'user_not_provisioned');
}

final class CoreForbiddenException extends CoreApiException {
  const CoreForbiddenException({
    required super.message,
    super.requestId,
    super.statusCode = 403,
  }) : super(code: 'forbidden');
}

final class CoreFeatureDisabledException extends CoreApiException {
  const CoreFeatureDisabledException({
    required super.message,
    super.requestId,
    super.statusCode = 403,
  }) : super(code: 'feature_disabled');
}

final class CoreNotFoundException extends CoreApiException {
  const CoreNotFoundException({
    required super.message,
    super.requestId,
    super.statusCode = 404,
  }) : super(code: 'not_found');
}

final class CorePersonNotSyncedException extends CoreApiException {
  const CorePersonNotSyncedException({
    required super.message,
    super.requestId,
    super.statusCode = 404,
  }) : super(code: 'person_not_synced');
}

final class CoreConflictException extends CoreApiException {
  const CoreConflictException({
    required super.message,
    super.requestId,
    super.statusCode = 409,
  }) : super(code: 'conflict');
}

final class CoreValidationException extends CoreApiException {
  final List<CoreFieldError> fields;

  const CoreValidationException({
    required this.fields,
    required super.message,
    super.requestId,
    super.statusCode = 422,
  }) : super(code: 'validation_failed');
}

final class CoreRateLimitedException extends CoreApiException {
  final int retryAfterSeconds;

  @override
  bool get isTransient => true;

  const CoreRateLimitedException({
    required this.retryAfterSeconds,
    required super.message,
    super.requestId,
    super.statusCode = 429,
  }) : super(code: 'rate_limited');
}

final class CoreServerException extends CoreApiException {
  @override
  bool get isTransient => true;

  const CoreServerException({
    required super.code,
    required super.message,
    super.requestId,
    super.statusCode,
  });

  /// A failure the Core did not answer with, such as a Keychain or Keystore
  /// that cannot be read or an answer this version cannot decode. Trying
  /// again may help, as with a failing server.
  CoreServerException.unexpected(Object error)
    : super(code: 'unexpected_error', message: '$error');
}

final class CoreNetworkException extends CoreApiException {
  @override
  bool get isTransient => true;

  const CoreNetworkException({
    required super.message,
    super.requestId,
    super.statusCode,
  }) : super(code: 'network_error');
}
