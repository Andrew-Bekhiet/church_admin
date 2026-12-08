import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FollowerView', () {
    test('says the Cairo day he last looked, as people write it, left to '
        'right', () {
      final follower = FollowerView(
        name: 'أبونا بولس',
        role: FollowerRole.priest,
        permissions: const [CoreServantPermission.view],
        // 23:00 UTC is already the next day in Cairo.
        lastViewedAt: DateTime.utc(2026, 12, 6, 23),
      );

      expect(
        follower.lastViewedLabel,
        'آخر مرة بص: ${'2026-12-07'.leftToRightDate}',
      );
    });
  });
}
