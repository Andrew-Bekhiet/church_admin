// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_date_time_now_in_tests/avoid_date_time_now_in_tests_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidDateTimeNowInTestsTest);
  });
}

@reflectiveTest
class AvoidDateTimeNowInTestsTest extends HouseRuleTestBase {
  @override
  String get ruleSettings => '''

    paths: [test/**]
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidDateTimeNowInTestsRule(optionsLoader: optionsLoader);

  Future<void> test_clockInATestFile() => assertDiagnosticsInRangesOfFile(
    'test/clock_test.dart',
    '''
DateTime read() => [!DateTime.now()!];
DateTime fixed() => DateTime(2026);
''',
    messageContainsAll: ['reads the clock'],
  );

  Future<void> test_clockInLibraryCode() => assertNoDiagnostics('''
DateTime read() => DateTime.now();
''');
}
