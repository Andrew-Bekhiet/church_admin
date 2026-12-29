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

  Future<void> test_cascadeInsideAnOperator() => assertDiagnosticsInRanges(
    '''
$_box
Box ifNull(Box? given) => given ?? (/*[0*/Box()..lock()/*0]*/);
bool isIterable() => (/*[1*/Box()..lock()/*1]*/) is Iterable;
''',
    messageContainsAll: ['nested inside a larger expression'],
  );

  Future<void> test_cascadeInsideAConditional() => assertDiagnosticsInRanges('''
$_box
Box ofIfNull(bool bar, Box? abc, Box def) => bar ? def : (/*[0*/abc ?? def..lock()/*0]*/);
Box? inABranch(bool bar, Box? abc) => bar ? abc : (/*[1*/Box()..lock()/*1]*/);
Box? asAnArgument(bool bar) => bar ? takes(/*[2*/Box()..lock()/*2]*/) : null;
''');

  Future<void> test_cascadeAsPropertyTarget() => assertDiagnosticsInRanges('''
$_box
List<int> f() => ([!Box()..lock()!]).items;
''');

  Future<void> test_cascadeAsWholeValue() => assertNoDiagnostics('''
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
    final map = {'a': Box()..lock()};
    print([box, list, map]);
  }
}
''');
}
