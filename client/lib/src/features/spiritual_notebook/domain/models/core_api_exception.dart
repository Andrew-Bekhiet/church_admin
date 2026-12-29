import 'dart:io' show HttpStatus;

import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_field_error.dart';

sealed class CoreApiException implements Exception {
  final String code;
  final String message;
  final String? requestId;
  final int? statusCode;

  bool get isTransient => false;

  /// Whether the Core turned the request down for what it asks: sent again
  /// as it is, it is turned down again.
  bool get isRefusal => false;

  /// Whether the Core may have done what was asked, its answer being lost.
  bool get isAnswerLost => false;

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
    super.statusCode = HttpStatus.unauthorized,
  }) : super(code: 'unauthenticated');
}

final class CoreTokenExpiredException extends CoreApiException {
  const CoreTokenExpiredException({
    required super.message,
    super.requestId,
    super.statusCode = HttpStatus.unauthorized,
  }) : super(code: 'token_expired');
}

final class CoreUserNotProvisionedException extends CoreApiException {
  const CoreUserNotProvisionedException({
    required super.message,
    super.requestId,
    super.statusCode = HttpStatus.forbidden,
  }) : super(code: 'user_not_provisioned');
}

final class CoreForbiddenException extends CoreApiException {
  @override
  bool get isRefusal => true;

  const CoreForbiddenException({
    required super.message,
    super.requestId,
    super.statusCode = HttpStatus.forbidden,
  }) : super(code: 'forbidden');
}

final class CoreFeatureDisabledException extends CoreApiException {
  /// One code stands for every feature; only the Core's words say which.
  bool get isAboutVerses => message.startsWith('Verses are');

  const CoreFeatureDisabledException({
    required super.message,
    super.requestId,
    super.statusCode = HttpStatus.forbidden,
  }) : super(code: 'feature_disabled');
}

final class CoreNotFoundException extends CoreApiException {
  @override
  bool get isRefusal => true;

  const CoreNotFoundException({
    required super.message,
    super.requestId,
    super.statusCode = HttpStatus.notFound,
  }) : super(code: 'not_found');
}

final class CorePersonNotSyncedException extends CoreApiException {
  const CorePersonNotSyncedException({
    required super.message,
    super.requestId,
    super.statusCode = HttpStatus.notFound,
  }) : super(code: 'person_not_synced');
}

final class CoreConflictException extends CoreApiException {
  @override
  bool get isRefusal => true;

  const CoreConflictException({
    required super.message,
    super.requestId,
    super.statusCode = HttpStatus.conflict,
  }) : super(code: 'conflict');
}

final class CoreValidationException extends CoreApiException {
  final List<CoreFieldError> fields;

  @override
  bool get isRefusal => true;

  const CoreValidationException({
    required this.fields,
    required super.message,
    super.requestId,
    super.statusCode = HttpStatus.unprocessableEntity,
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
    super.statusCode = HttpStatus.tooManyRequests,
  }) : super(code: 'rate_limited');
}

final class CoreServerException extends CoreApiException {
  @override
  bool get isTransient => true;

  @override
  bool get isAnswerLost => true;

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

  @override
  bool get isAnswerLost => true;

  const CoreNetworkException({
    required super.message,
    super.requestId,
    super.statusCode,
  }) : super(code: 'network_error');
}
