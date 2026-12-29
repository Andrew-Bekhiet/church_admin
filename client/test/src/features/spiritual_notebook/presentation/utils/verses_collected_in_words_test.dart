import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/verses_collected_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the verses collected are counted in Arabic grammar', () {
    expect(
      [
        for (final count in [1, 2, 3, 10, 11, 100])
          count.versesCollectedInWords,
      ],
      [
        'آية واحدة جمعتها',
        'آيتين جمعتهم',
        '٣ آيات جمعتهم',
        '١٠ آيات جمعتهم',
        '١١ آية جمعتهم',
        '١٠٠ آية جمعتهم',
      ],
    );
  });
}
