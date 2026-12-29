import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_view_in_words.dart';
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
        ruleSetBy(
          'account',
          name: servant,
          since: effectiveDate,
        ).setByIn(t, ownRule: false),
        'حطّه $servant · من يوم: ${effectiveDate.leftToRightDate}',
      );
    });

    test("a rule of the program says it is the program's", () {
      expect(
        ruleSetBy('program').setByIn(t, ownRule: false),
        'من البرنامج',
      );
    });

    test('his own rule that names no one reads as personal', () {
      expect(ruleSetBy('account').setByIn(t, ownRule: true), 'شخصي');
    });

    test(
      "a member's rule set by an account no one can name says only the day",
      () {
        expect(
          ruleSetBy(
            'account',
            since: effectiveDate,
          ).setByIn(t, ownRule: false),
          'من يوم: ${effectiveDate.leftToRightDate}',
        );
      },
    );
  });
}
