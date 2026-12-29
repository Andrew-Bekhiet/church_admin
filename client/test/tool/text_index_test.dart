import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/texts/text_index.dart';
import '../../tool/src/texts/text_plan.dart';

void main() {
  test('a text with values is found by its words, with typed parameters', () {
    final index = TextIndex({
      'places': r'''
list:
  shown: "${count: String} من ${total}"
''',
    });

    final entry = index.entriesOf('{} من {}').single;

    expect(entry.path, 'places.list.shown');
    expect(entry.parameters, [
      (name: 'count', type: 'String'),
      (name: 'total', type: 'Object'),
    ]);
  });

  test('two keys that hold the same text are both found', () {
    final index = TextIndex({
      'places': 'edit:\n  name: الاسم\nview:\n  name: الاسم\n',
    });

    expect(index.entriesOf('الاسم').map((entry) => entry.path), [
      'places.edit.name',
      'places.view.name',
    ]);
  });

  test('the texts of an enum are found by value, not as single texts', () {
    final index = TextIndex({
      'kit': 'label(context=Gender, param=gender):\n  male: ذكر\n',
    });

    expect(index.entriesOf('ذكر'), isEmpty);
    expect(index.enumTexts.single.path, 'kit.label');
    expect(index.enumTexts.single.parameter, 'gender');
    expect(index.enumTexts.single.templates, {'male': 'ذكر'});
  });

  test('a plan answers for a file with the entry of the nearest folder', () {
    final plan = TextPlan.parse('''
keys:
  screens:
    الاسم: places.edit.name
  screens/view.dart:
    الاسم: places.view.name
stays:
  شارع: cut from the start of a name
  data/verses.dart: the verses themselves
''');

    expect(plan.keyFor('الاسم', path: 'screens/edit.dart'), 'places.edit.name');
    expect(plan.keyFor('الاسم', path: 'screens/view.dart'), 'places.view.name');
    expect(plan.keyFor('الاسم', path: 'widgets/name.dart'), isNull);
    expect(plan.stays('شارع', path: 'domain/address.dart'), isTrue);
    expect(plan.stays('آية', path: 'data/verses.dart'), isTrue);
    expect(plan.stays('آية', path: 'domain/address.dart'), isFalse);
  });
}
