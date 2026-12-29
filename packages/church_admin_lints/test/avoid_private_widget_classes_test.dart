// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_private_widget_classes/avoid_private_widget_classes_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidPrivateWidgetClassesTest);
  });
}

@reflectiveTest
class AvoidPrivateWidgetClassesTest extends HouseRuleTestBase {
  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidPrivateWidgetClassesRule(optionsLoader: optionsLoader);

  Future<void> test_privateStatelessWidget() => assertDiagnosticsInRanges(
    '''
import 'package:flutter/widgets.dart';
class [!_Hidden!] extends StatelessWidget {
  const _Hidden();
  @override
  Widget build(BuildContext context) => const SizedBox();
}
const Object hidden = _Hidden();
''',
    messageContainsAll: ["'_Hidden'"],
  );

  Future<void> test_privateStateOfAPublicWidget() => assertNoDiagnostics('''
import 'package:flutter/widgets.dart';
class Counter extends StatefulWidget {
  const Counter({super.key});
  @override
  State<Counter> createState() => _CounterState();
}
class _CounterState extends State<Counter> {
  @override
  Widget build(BuildContext context) => const SizedBox();
}
''');

  Future<void> test_privateNonWidgetClass() => assertNoDiagnostics('''
class _Helper {}
final Object helper = _Helper();
''');
}
