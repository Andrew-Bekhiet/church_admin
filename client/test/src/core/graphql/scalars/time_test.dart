import 'package:church_admin/src/core/graphql/scalars/time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a time of day read from Postgres keeps its hour and minute', () {
    expect(timeFromString('17:05:00'), const TimeOfDay(hour: 17, minute: 5));
  });

  test('a time of day is written to Postgres with two-digit parts', () {
    expect(timeToString(const TimeOfDay(hour: 9, minute: 5)), '09:05:00');
  });
}
