import 'dart:convert';

import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_push.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_push_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CorePush', () {
    test('reads the code and the ids in its params', () {
      expect(
        CorePush.tryParse({
          'code': 'coreFollowUp',
          'params': jsonEncode({
            'cohort_id': 'cohort-1',
            'profile_id': 'p-1',
            'inbox_item_id': 'inbox-1',
          }),
        }),
        const CorePush(
          code: CorePushCode.followUp,
          coreCohortId: 'cohort-1',
          profileId: 'p-1',
          inboxItemId: 'inbox-1',
        ),
      );
    });

    test('reads params sent as an object too', () {
      expect(
        CorePush.tryParse(const {
          'code': 'coreMedal',
          'params': {'profile_id': 'p-1'},
        }),
        const CorePush(code: CorePushCode.medal, profileId: 'p-1'),
      );
    });

    test('params that are not an object read as none', () {
      for (final params in ['', 'not json', '[1]', 7]) {
        expect(
          CorePush.tryParse({'code': 'coreMedal', 'params': params}),
          const CorePush(code: CorePushCode.medal),
          reason: '$params',
        );
      }
    });

    test('a push with no data or no Core code is not a Core push', () {
      expect(CorePush.tryParse(null), isNull);
      expect(CorePush.tryParse(const {}), isNull);
      expect(CorePush.tryParse(const {'code': 'newClass'}), isNull);
    });
  });
}
