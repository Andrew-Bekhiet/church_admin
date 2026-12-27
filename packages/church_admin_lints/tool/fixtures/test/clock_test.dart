import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a fixed date does not depend on the clock', () {
    // expect_lint: avoid_date_time_now_in_tests
    final now = DateTime.now();
    final fixed = DateTime.utc(2026, 1, 2);
    expect(now.isAfter(fixed), isTrue);
  });
}
