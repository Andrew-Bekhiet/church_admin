import 'package:church_admin/src/core/utils/change_report.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a report of a change names the changed fields without their values',
    () {
      final mina = Person(id: 'person-1', name: 'مينا');
      final renamed = mina.copyWith(name: 'مينا جرجس');

      expect(renamed.describeChangeForReport(from: mina), {
        'objectType': 'Person',
        'objectId': 'person-1',
        'changedFields': ['name'],
      });
    },
  );

  test('an unchanged record has no changed fields', () {
    final mina = Person(id: 'person-1', name: 'مينا');

    final report = mina.describeChangeForReport(from: mina.copyWith());

    expect(report, containsPair('changedFields', isEmpty));
  });

  test('a new record names all its filled fields without their values', () {
    const privateNotes = 'ملاحظة خاصة';
    final mina = Person(id: 'person-1', name: 'مينا', notes: privateNotes);

    final report = mina.describeChangeForReport(from: null);

    expect(report['changedFields'], [
      for (final MapEntry(key: name, :value) in mina.toJson().entries)
        if (value != null) name,
    ]);
    expect(report.toString(), isNot(contains(mina.name)));
    expect(report.toString(), isNot(contains(privateNotes)));
  });
}
