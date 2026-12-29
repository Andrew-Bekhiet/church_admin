import 'package:church_admin/src/features/spiritual_notebook/utils/first_letter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('firstLetter', () {
    test('skips the spaces a name starts with', () {
      expect(' مينا'.firstLetter, 'م');
    });

    test('is none for a blank name', () {
      expect(' '.firstLetter, isNull);
    });
  });
}
