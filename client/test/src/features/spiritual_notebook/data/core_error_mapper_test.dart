import 'package:church_admin/src/features/spiritual_notebook/data/core_error_mapper.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_field_error.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreErrorMapper', () {
    const validationFailure = {
      'error': {
        'code': 'validation_failed',
        'message': 'A field is invalid',
        'details': {
          'fields': [
            {
              'field': 'effective_date',
              'problems': ['effective_date is before 2026-12-01'],
            },
          ],
        },
      },
      'request_id': 'req_01TEST',
    };

    test('a validation failure carries the fields the Core refused', () {
      final exception = CoreErrorMapper.fromResponse(
        statusCode: 422,
        data: validationFailure,
      );

      expect(
        exception,
        isA<CoreValidationException>().having(
          (validation) => validation.fields,
          'fields',
          const [
            CoreFieldError(
              field: 'effective_date',
              problems: ['effective_date is before 2026-12-01'],
            ),
          ],
        ),
      );
    });

    test('the request id is read from the answer', () {
      final exception = CoreErrorMapper.fromResponse(
        statusCode: 422,
        data: validationFailure,
      );

      expect(exception.requestId, 'req_01TEST');
    });

    test('a rate limit carries the wait the Core asked for', () {
      final exception = CoreErrorMapper.fromResponse(
        statusCode: 429,
        data: {
          'error': {
            'code': 'rate_limited',
            'message': 'Too many attempts',
            'details': {'retry_after_seconds': 180},
          },
          'request_id': 'req_02TEST',
        },
      );

      expect((exception as CoreRateLimitedException).retryAfterSeconds, 180);
    });

    test('a user the Core has not synced yet is told apart from a refusal', () {
      final exception = CoreErrorMapper.fromResponse(
        statusCode: 403,
        data: {
          'error': {
            'code': 'user_not_provisioned',
            'message': 'Not synced yet',
          },
          'request_id': 'req_03TEST',
        },
      );

      expect(exception, isA<CoreUserNotProvisionedException>());
    });

    test('a feature switched off is told apart from a refusal', () {
      final exception = CoreErrorMapper.fromResponse(
        statusCode: 403,
        data: {
          'error': {'code': 'feature_disabled', 'message': 'Disabled'},
        },
      );

      expect(exception, isA<CoreFeatureDisabledException>());
    });

    test('a person not synced yet is told apart from a missing one', () {
      final exception = CoreErrorMapper.fromResponse(
        statusCode: 404,
        data: {
          'error': {'code': 'person_not_synced', 'message': 'Not synced'},
        },
      );

      expect(exception, isA<CorePersonNotSyncedException>());
    });

    final bodylessCases = [
      (status: 401, expected: isA<CoreUnauthenticatedException>()),
      (status: 403, expected: isA<CoreForbiddenException>()),
      (status: 404, expected: isA<CoreNotFoundException>()),
      (status: 409, expected: isA<CoreConflictException>()),
      (status: 422, expected: isA<CoreValidationException>()),
      (status: 429, expected: isA<CoreRateLimitedException>()),
      (status: 500, expected: isA<CoreServerException>()),
      (status: 502, expected: isA<CoreServerException>()),
    ];
    for (final (:status, :expected) in bodylessCases) {
      test('a bare $status from a gateway keeps the meaning of its status', () {
        final exception = CoreErrorMapper.fromResponse(
          statusCode: status,
          data: '<html>Bad gateway</html>',
        );

        expect(exception, expected);
      });
    }

    test('the request id falls back to the X-Request-Id header', () {
      final exception = CoreErrorMapper.fromResponse(
        statusCode: 500,
        data: null,
        headerRequestId: 'req_from_header',
      );

      expect(exception.requestId, 'req_from_header');
    });

    test('the wait falls back to the Retry-After header', () {
      final exception = CoreErrorMapper.fromResponse(
        statusCode: 429,
        data: {
          'error': {'code': 'rate_limited', 'message': 'Too many attempts'},
        },
        headerRetryAfter: '45',
      );

      expect((exception as CoreRateLimitedException).retryAfterSeconds, 45);
    });

    test('a request that never reached the Core is a network error', () {
      final exception = CoreErrorMapper.fromDioException(
        DioException.connectionError(
          requestOptions: RequestOptions(path: '/v1/profiles'),
          reason: 'Offline',
        ),
      );

      expect(exception, isA<CoreNetworkException>());
    });
  });
}
