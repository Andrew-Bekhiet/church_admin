import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';

typedef _CoreExceptionFactory = CoreApiException Function({
  required String message,
  String? requestId,
  int? statusCode,
});

class CoreErrorMapper {
  static const int defaultRetryAfterSeconds = 60;
  static const int _unauthorizedStatus = 401;
  static const int _forbiddenStatus = 403;
  static const int _notFoundStatus = 404;
  static const int _conflictStatus = 409;
  static const int _unprocessableEntityStatus = 422;
  static const int _tooManyRequestsStatus = 429;

  static const Map<String, _CoreExceptionFactory> _exceptionByCode = {
    'token_expired': CoreTokenExpiredException.new,
    'unauthenticated': CoreUnauthenticatedException.new,
    'user_not_provisioned': CoreUserNotProvisionedException.new,
    'feature_disabled': CoreFeatureDisabledException.new,
    'forbidden': CoreForbiddenException.new,
    'person_not_synced': CorePersonNotSyncedException.new,
    'not_found': CoreNotFoundException.new,
    'conflict': CoreConflictException.new,
  };

  static CoreApiException fromDioException(DioException exception) {
    if (exception.error case final CoreApiException alreadyMapped) {
      return alreadyMapped;
    }

    final response = exception.response;
    if (response == null) {
      return CoreNetworkException(
        message: exception.message ?? 'Network request failed',
      );
    }

    return fromResponse(
      statusCode: response.statusCode,
      data: response.data,
      headerRequestId: response.headers.value('x-request-id'),
      headerRetryAfter: response.headers.value('retry-after'),
    );
  }

  static CoreApiException fromResponse({
    required int? statusCode,
    required Object? data,
    String? headerRequestId,
    String? headerRetryAfter,
  }) {
    final body = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};
    final error = body['error'] is Map<String, dynamic>
        ? body['error'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final details = error['details'] is Map<String, dynamic>
        ? error['details'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final code = error['code']?.toString() ?? _fallbackCode(statusCode);
    final message = error['message']?.toString() ?? 'Request failed';
    final requestId = body['request_id']?.toString() ?? headerRequestId;

    if (_exceptionByCode[code] case final create?) {
      return create(
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      );
    }

    return switch (code) {
      'validation_failed' => CoreValidationException(
        message: message,
        fields: _parseFields(details['fields']),
        requestId: requestId,
        statusCode: statusCode,
      ),
      'rate_limited' => CoreRateLimitedException(
        message: message,
        retryAfterSeconds: _parseRetryAfter(details, headerRetryAfter),
        requestId: requestId,
        statusCode: statusCode,
      ),
      _ => CoreServerException(
        code: code,
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      ),
    };
  }

  static String _fallbackCode(int? statusCode) => switch (statusCode) {
    _unauthorizedStatus => 'unauthenticated',
    _forbiddenStatus => 'forbidden',
    _notFoundStatus => 'not_found',
    _conflictStatus => 'conflict',
    _unprocessableEntityStatus => 'validation_failed',
    _tooManyRequestsStatus => 'rate_limited',
    _ => 'internal_error',
  };

  static List<CoreFieldError> _parseFields(Object? rawFields) {
    if (rawFields is! List) return const [];

    return rawFields
        .whereType<Map<String, dynamic>>()
        .map(CoreFieldError.fromJson)
        .toList();
  }

  static int _parseRetryAfter(
    Map<String, dynamic> details,
    String? headerRetryAfter,
  ) {
    final fromDetails = (details['retry_after_seconds'] as num?)?.toInt();
    if (fromDetails != null && fromDetails > 0) return fromDetails;

    final fromHeader = int.tryParse(headerRetryAfter ?? '');
    if (fromHeader != null && fromHeader > 0) return fromHeader;

    return defaultRetryAfterSeconds;
  }
}
