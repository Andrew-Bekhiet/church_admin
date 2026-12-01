import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreErrorMapper', () {
    test(
      'maps validation_failed with top-level request_id and field errors',
      () {
        final exception = CoreErrorMapper.fromResponse(
          statusCode: 422,
          data: {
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
          },
        );

        expect(exception, isA<CoreValidationException>());
        final validation = exception as CoreValidationException;
        expect(validation.requestId, 'req_01TEST');
        expect(validation.fields, const [
          CoreFieldError(
            field: 'effective_date',
            problems: ['effective_date is before 2026-12-01'],
          ),
        ]);
      },
    );

    test('maps rate_limited with retry_after_seconds from details', () {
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

      expect(exception, isA<CoreRateLimitedException>());
      expect((exception as CoreRateLimitedException).retryAfterSeconds, 180);
    });

    test('maps user_not_provisioned to CoreUserNotProvisionedException', () {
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

    test(
      'maps feature_disabled and person_not_synced to their typed errors',
      () {
        final featureDisabled = CoreErrorMapper.fromResponse(
          statusCode: 403,
          data: {
            'error': {'code': 'feature_disabled', 'message': 'Disabled'},
          },
        );
        final personNotSynced = CoreErrorMapper.fromResponse(
          statusCode: 404,
          data: {
            'error': {'code': 'person_not_synced', 'message': 'Not synced'},
          },
        );

        expect(featureDisabled, isA<CoreFeatureDisabledException>());
        expect(personNotSynced, isA<CorePersonNotSyncedException>());
      },
    );
  });
}
