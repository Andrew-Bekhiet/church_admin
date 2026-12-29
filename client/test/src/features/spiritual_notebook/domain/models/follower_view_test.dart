import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/follower_view_in_words.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar_EG'));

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
        follower.lastViewedIn(t),
        'آخر مرة بص: ${'2026-12-07'.leftToRightDate}',
      );
    });

    test('reads every field of a follower the Core answers', () {
      expect(
        FollowerView.fromJson(const {
          'name': 'أبونا بولس',
          'role': 'priest',
          'permissions': ['view'],
          'last_viewed_at': '2026-12-06T23:00:00Z',
        }),
        FollowerView(
          name: 'أبونا بولس',
          role: FollowerRole.priest,
          permissions: const [CoreServantPermission.view],
          lastViewedAt: DateTime.utc(2026, 12, 6, 23),
        ),
      );
    });

    test('a follower with no fields, or a role this version does not know, '
        'is a servant who may do nothing and never looked', () {
      const nobody = FollowerView(
        name: '',
        role: FollowerRole.servant,
        permissions: [],
      );

      expect(FollowerView.fromJson(const {}), nobody);
      expect(
        FollowerView.fromJson(const {
          'role': 'bishop',
          'permissions': 'view',
          'last_viewed_at': 'yesterday',
        }),
        nobody,
      );
    });
  });
}
