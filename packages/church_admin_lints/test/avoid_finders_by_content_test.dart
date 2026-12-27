// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_finders_by_content/avoid_finders_by_content_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidFindersByContentTest);
    defineReflectiveTests(AvoidConfiguredFindersTest);
  });
}

@reflectiveTest
class AvoidFindersByContentTest extends HouseRuleTestBase {
  static const finders = '''
class CommonFinders {
  const CommonFinders();
  Object text(String text) => text;
  Object bySemanticsLabel(String label) => label;
  Object byKey(Object key) => key;
}
const CommonFinders find = CommonFinders();
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidFindersByContentRule(optionsLoader: optionsLoader);

  Future<void> test_findByText() => assertLintAt('''
$finders
Object finder() => find.text('Save');
''', "find.text('Save')");

  Future<void> test_findByKey() => assertNoDiagnostics('''
$finders
Object finder() => find.byKey('save');
''');
}

@reflectiveTest
class AvoidConfiguredFindersTest extends HouseRuleTestBase {
  @override
  String get ruleSettings => '''

    finders: [bySemanticsLabel]
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidFindersByContentRule(optionsLoader: optionsLoader);

  Future<void> test_configuredFinder() => assertLintAt('''
${AvoidFindersByContentTest.finders}
Object finder() => find.bySemanticsLabel('Save');
''', "find.bySemanticsLabel('Save')");

  Future<void> test_finderThatIsNotConfigured() => assertNoDiagnostics('''
${AvoidFindersByContentTest.finders}
Object finder() => find.text('Save');
''');
}
