// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_returning_closures/avoid_returning_closures_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidReturningClosuresTest);
  });
}

@reflectiveTest
class AvoidReturningClosuresTest extends HouseRuleTestBase {
  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidReturningClosuresRule(optionsLoader: optionsLoader);

  Future<void> test_arrowMethod() => assertLintAt(
    '''
class Form {
  int Function() collate(int typed) => () => typed;
}
''',
    '()',
    startingAfter: '=> ',
    messageContainsAll: ["'collate'"],
  );

  Future<void> test_returnStatementInOneBranch() => assertLintAt(
    '''
int Function(int) adder(bool twice) {
  if (twice) return (x) => x + 2;
  return adder(true);
}
''',
    '(x)',
    messageContainsAll: ["'adder'"],
  );

  Future<void> test_getterThroughConditional() => assertLintAt(
    '''
class Button {
  final bool enabled;
  Button(this.enabled);
  void Function()? get onTap => enabled ? () {} : null;
}
''',
    '()',
    startingAfter: 'enabled ? ',
    messageContainsAll: ["'onTap'"],
  );

  Future<void> test_switchBranch() => assertLintAt(
    '''
void Function()? openerOf(int? id) => switch (id) {
  final int id => () => print(id),
  null => null,
};
''',
    '()',
    startingAfter: 'final int id => ',
  );

  Future<void> test_closureReturningClosure() => assertLintAt(
    '''
final find = (int kind) => (String name) => name.length + kind;
''',
    '(String name)',
    messageContainsAll: ['A closure'],
  );

  Future<void> test_closuresPassedAsArguments() => assertNoDiagnostics('''
List<int> doubled(List<int> items) => items.map((x) => x * 2).toList();
''');

  Future<void> test_storedCallback() => assertNoDiagnostics('''
class Button {
  final void Function()? onTap;
  final void Function() fallback;
  Button(this.onTap, this.fallback);
  void Function() get action => onTap ?? fallback;
}
''');
}
