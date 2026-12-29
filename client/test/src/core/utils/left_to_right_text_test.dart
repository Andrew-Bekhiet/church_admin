import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar_EG'));

  const birthDate = '2008-03-16';
  const phone = '+20 100 123 4567';

  /// Where each of [parts] starts from the left once [line] is laid out as
  /// a right-to-left line, as the screen draws it.
  List<double> leftEdgesIn(String line, List<String> parts) {
    final painter = TextPainter(
      text: TextSpan(text: line),
      textDirection: TextDirection.rtl,
    )..layout();
    addTearDown(painter.dispose);

    return [
      for (final part in parts)
        painter
            .getBoxesForSelection(
              TextSelection(
                baseOffset: line.indexOf(part),
                extentOffset: line.indexOf(part) + part.length,
              ),
            )
            .map((box) => box.left)
            .min,
    ];
  }

  group('LeftToRightText', () {
    test('writes a day as people read it, in Arabic-Indic digits, set apart '
        'left to right', () {
      expect(birthDate.leftToRightDate, '\u2066\u202D٢٠٠٨/٣/١٦\u202C\u2069');
    });

    test('keeps a phone as written, in Arabic-Indic digits, set apart left '
        'to right', () {
      expect(
        phone.leftToRightWithArabicDigits,
        '\u2066\u202D+٢٠ ١٠٠ ١٢٣ ٤٥٦٧\u202C\u2069',
      );
    });

    test('keeps a text that is not a day as written', () {
      expect('قريبا'.leftToRightDate, 'قريبا'.leftToRightWithArabicDigits);
    });

    test('a day in a right-to-left line shows its year on the left and its '
        'day on the right', () {
      final line = 'تاريخ الميلاد: ${birthDate.leftToRightDate} تقريبا';

      expect(leftEdgesIn(line, ['٢٠٠٨', '٣', '١٦']), isSorted<num>());
    });

    test('a phone in a right-to-left line shows its «+» on the left, then '
        'its digits in the order written', () {
      final line = 'موبايله: ${phone.leftToRightWithArabicDigits} للبيت';

      expect(
        leftEdgesIn(line, ['+', '٢٠', '١٠٠', '١٢٣', '٤٥٦٧']),
        isSorted<num>(),
      );
    });
  });
}
