// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_assignment_in_argument/avoid_assignment_in_argument_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidAssignmentInArgumentTest);
  });
}

@reflectiveTest
class AvoidAssignmentInArgumentTest extends HouseRuleTestBase {
  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidAssignmentInArgumentRule(optionsLoader: optionsLoader);

  Future<void> test_assignmentAsPositionalArgument() => assertLintAt(
    '''
int? last;
int takes(int value) => value;
int run() => takes(last = 1);
''',
    'last = 1',
  );

  Future<void> test_assignmentAsNamedArgument() => assertLintAt(
    '''
int? last;
int takes({int? value}) => value ?? 0;
int run() => takes(value: last = 2);
''',
    'last = 2',
  );

  Future<void> test_assignmentInItsOwnStatement() => assertNoDiagnostics('''
int? last;
int takes(int value) => value;
int run() {
  last = 1;
  return takes(1);
}
''');
}
