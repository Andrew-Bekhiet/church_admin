// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_nested_cascade/avoid_nested_cascade_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidNestedCascadeTest);
  });
}

@reflectiveTest
class AvoidNestedCascadeTest extends HouseRuleTestBase {
  static const _box = '''
class Box {
  List<int> items = [];
  void lock() {}
}
Box takes(Box box) => box;
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidNestedCascadeRule(optionsLoader: optionsLoader);

  Future<void> test_cascadeInsideConditional() async {
    const content =
        '''
$_box
Box f(bool bar, Box? abc, Box def) => bar ? def : (abc ?? def..lock());
''';
    await assertDiagnostics(content, [
      lint(content.indexOf('abc ?? def..lock()'), 18),
    ]);
  }

  Future<void> test_cascadeInsideIfNull() async {
    const content =
        '''
$_box
Box f(Box? given) => given ?? (Box()..lock());
''';
    await assertDiagnostics(content, [lint(content.indexOf('Box()..'), 13)]);
  }

  Future<void> test_cascadeAsPropertyTarget() async {
    const content =
        '''
$_box
List<int> f() => (Box()..lock()).items;
''';
    await assertDiagnostics(content, [lint(content.indexOf('Box()..'), 13)]);
  }

  Future<void> test_cascadeArgumentInsideConditional() async {
    const content =
        '''
$_box
Box? f(bool bar) => bar ? takes(Box()..lock()) : null;
''';
    await assertDiagnostics(content, [lint(content.indexOf('Box()..'), 13)]);
  }

  Future<void> test_cascadeAsWholeValue() async {
    await assertNoDiagnostics('''
$_box
class Holder {
  Box field = Box()..lock();
  Box? assigned;
  Box get fresh => Box()..lock();
  void run(bool bar) {
    final box = Box()..lock();
    takes(Box()..lock());
    assigned = Box()..lock();
    final list = [Box()..lock(), if (bar) Box()..lock()];
    print([box, list]);
  }
}
''');
  }
}
