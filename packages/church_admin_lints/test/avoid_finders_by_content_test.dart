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
  Object textContaining(String text) => text;
  Object widgetWithText(Type type, String text) => text;
  Object byIcon(Object icon) => icon;
  Object widgetWithIcon(Type type, Object icon) => icon;
  Object byTooltip(String tooltip) => tooltip;
  Object bySemanticsLabel(String label) => label;
  Object byKey(Object key) => key;
  Object byType(Type type) => type;
}
const CommonFinders find = CommonFinders();
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidFindersByContentRule(optionsLoader: optionsLoader);

  Future<void> test_findByText() => assertDiagnosticsInRanges(
    '''
$finders
Object finder() => [!find.text('Save')!];
''',
    messageContainsAll: ["'find.text'"],
  );

  Future<void> test_otherFindersByContent() => assertDiagnosticsInRanges('''
$finders
List<Object> finders() => [
  /*[0*/find.textContaining('Sav')/*0]*/,
  /*[1*/find.widgetWithText(Object, 'Save')/*1]*/,
  /*[2*/find.byIcon(0xe000)/*2]*/,
  /*[3*/find.widgetWithIcon(Object, 0xe000)/*3]*/,
  /*[4*/find.byTooltip('Save')/*4]*/,
];
''');

  Future<void> test_findersByIdentity() => assertNoDiagnostics('''
$finders
List<Object> finders() => [find.byKey('save'), find.byType(Object)];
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

  Future<void> test_configuredFinder() => assertDiagnosticsInRanges('''
${AvoidFindersByContentTest.finders}
Object finder() => [!find.bySemanticsLabel('Save')!];
''');

  Future<void> test_finderThatIsNotConfigured() => assertNoDiagnostics('''
${AvoidFindersByContentTest.finders}
Object finder() => find.text('Save');
''');
}
