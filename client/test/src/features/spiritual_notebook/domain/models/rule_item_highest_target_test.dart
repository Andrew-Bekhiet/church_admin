import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a counted item never asks for more than the Core takes', () {
    const prayer = RuleItem(
      key: 'jesus_prayer',
      type: CoreItemType.count,
      target: 50,
      core: false,
    );

    expect(prayer.withTargetWithinLimits(5000).target, 1000);
  });
}
