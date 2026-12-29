import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final mina = Person(id: 'person-1', name: 'مينا', notes: 'ملاحظة خاصة');

  test(
    'a report of a change names the changed fields without their values',
    () {
      final renamed = mina.copyWith(name: 'مينا جرجس');

      expect(renamed.describeChangeForReport(from: mina), {
        'objectType': 'Person',
        'objectId': 'person-1',
        'changedFields': ['name'],
      });
    },
  );

  test('an unchanged record has no changed fields', () {
    final report = mina.describeChangeForReport(from: mina.copyWith());

    expect(report, containsPair('changedFields', isEmpty));
  });

  test('a new record names the fields that were filled', () {
    final report = mina.describeChangeForReport(from: null);

    expect(report['changedFields'], containsAll(['id', 'name', 'notes']));
    expect(report.toString(), isNot(contains(mina.name)));
    expect(report.toString(), isNot(contains('ملاحظة خاصة')));
  });
}
