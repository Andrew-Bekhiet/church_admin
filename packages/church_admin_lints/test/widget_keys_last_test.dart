// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/widget_keys_last/widget_keys_last_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(WidgetKeysLastTest);
  });
}

@reflectiveTest
class WidgetKeysLastTest extends HouseRuleTestBase {
  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      WidgetKeysLastRule(optionsLoader: optionsLoader);

  Future<void> test_keysBeforeAnotherClass() => assertDiagnosticsInRanges(
    '''
abstract class WidgetKeys {}
class Lock {}
abstract final class [!LockKeys!] extends WidgetKeys {}
class LockState {}
''',
    messageContainsAll: ["'LockKeys'"],
  );

  Future<void> test_severalKeyClassesAtTheEnd() => assertNoDiagnostics('''
abstract class WidgetKeys {}
class Lock {}
abstract final class LockKeys extends WidgetKeys {}
abstract final class LockDialogKeys extends WidgetKeys {}
''');
}
