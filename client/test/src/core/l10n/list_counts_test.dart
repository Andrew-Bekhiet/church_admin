import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final texts = AppLocale.arEg.buildSync();

  test('the number of search results is in Arabic digits', () {
    expect(
      texts.advancedSearch.results.count(
        totalCount: 1250,
        typeLabel: 'المخدومين',
      ),
      '١٢٥٠ من المخدومين',
    );
  });

  test('the number of people in a class or a group is in Arabic digits', () {
    expect(texts.meetings.meetingDetails.personsCount(count: 34), '٣٤ مخدوم');
  });
}
