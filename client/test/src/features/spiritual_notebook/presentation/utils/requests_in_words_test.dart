import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/requests_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (count, words) in const [
    (1, 'طلب واحد'),
    (2, 'طلبين'),
    (10, '١٠ طلبات'),
    (11, '١١ طلب'),
    (103, '١٠٣ طلبات'),
  ]) {
    test('$count requests read «$words»', () {
      expect(count.requestsInWords, words);
    });
  }
}
