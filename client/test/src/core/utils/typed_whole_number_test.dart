import 'package:church_admin/src/core/utils/typed_whole_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TypedWholeNumber', () {
    test('a number typed in Latin, Arabic-Indic or Persian digits reads as '
        'its number', () {
      expect(
        [' 320', '٣٢٠', '۳۲۰ '].map((typed) => typed.asTypedWholeNumber),
        [320, 320, 320],
      );
    });

    test('a number with letters in it, in words, or not whole reads as '
        'none', () {
      expect(
        ['٣٢٠ص', 'تلتمية', '12.5', 'NaN', ''].map(
          (typed) => typed.asTypedWholeNumber,
        ),
        [null, null, null, null, null],
      );
    });
  });
}
