import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

/// How a rule says who set it and from which day.
void main() {
  const effectiveDate = '2026-11-21';

  RuleView ruleSetBy(String kind, {String? name, String? since}) => RuleView(
    source: RuleSource.personal,
    setByKind: kind,
    setByName: name,
    effectiveDate: since,
    weekdays: const [],
    offeredItems: const [],
  );

  group('RuleView.setByInWords', () {
    test('a rule a servant set names him, then the day it applies from', () {
      const servant = 'أبونا مينا';

      expect(
        ruleSetBy('servant', name: servant, since: effectiveDate).setByInWords,
        'حطّه $servant · من يوم: ${effectiveDate.leftToRightDate}',
      );
    });

    test("a rule of the program says it is the program's", () {
      expect(ruleSetBy('program').setByInWords, 'من البرنامج');
    });

    test('a rule that names no one reads as personal', () {
      expect(ruleSetBy('account').setByInWords, 'شخصي');
    });
  });
}
