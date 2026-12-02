import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';

class CoreErrorMapper {
  static const int defaultRetryAfterSeconds = 60;

  static CoreApiException fromDioException(DioException exception) {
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

    return switch (code) {
      'token_expired' => CoreTokenExpiredException(
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      ),
      'unauthenticated' => CoreUnauthenticatedException(
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      ),
      'user_not_provisioned' => CoreUserNotProvisionedException(
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      ),
      'feature_disabled' => CoreFeatureDisabledException(
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      ),
      'forbidden' => CoreForbiddenException(
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      ),
      'person_not_synced' => CorePersonNotSyncedException(
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      ),
      'not_found' => CoreNotFoundException(
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      ),
      'conflict' => CoreConflictException(
        message: message,
        requestId: requestId,
        statusCode: statusCode,
      ),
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
    401 => 'unauthenticated',
    403 => 'forbidden',
    404 => 'not_found',
    409 => 'conflict',
    422 => 'validation_failed',
    429 => 'rate_limited',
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

    final fromHeader = headerRetryAfter != null
        ? int.tryParse(headerRetryAfter)
        : null;
    if (fromHeader != null && fromHeader > 0) return fromHeader;

    return defaultRetryAfterSeconds;
  }
}
