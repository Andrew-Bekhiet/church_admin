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

  Future<void> test_assignmentAsAnArgument() => assertDiagnosticsInRanges(
    '''
int? last;
int takes(int value, {int? other}) => value;
int positional() => takes(/*[0*/last = 1/*0]*/);
int named() => takes(1, other: /*[1*/last = 2/*1]*/);
int inParentheses() => takes((/*[2*/last = 3/*2]*/));
''',
    messageContainsAll: ['Assignment inside an argument'],
  );

  Future<void> test_assignmentInItsOwnStatement() => assertNoDiagnostics('''
int? last;
int takes(int value) => value;
int run() {
  last = 1;
  return takes(1);
}
''');

  Future<void> test_assignmentInAListElement() => assertNoDiagnostics('''
int? last;
List<int?> values() => [last = 5];
''');
}
