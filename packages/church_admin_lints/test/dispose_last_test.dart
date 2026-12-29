// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/dispose_last/dispose_last_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DisposeLastTest);
  });
}

@reflectiveTest
class DisposeLastTest extends HouseRuleTestBase {
  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      DisposeLastRule(optionsLoader: optionsLoader);

  Future<void> test_disposeBeforeAnotherMember() => assertDiagnosticsInRanges(
    '''
class Controller {
  void [!dispose!]() {}
  void other() {}
}
''',
    messageContainsAll: ['last member of the class'],
  );

  Future<void> test_disposeOfAWidgetStateBeforeAnotherMember() =>
      assertDiagnosticsInRanges('''
import 'package:flutter/widgets.dart';

class Page extends StatefulWidget {
  const Page({super.key});
  @override
  State<Page> createState() => PageState();
}

class PageState extends State<Page> {
  @override
  Widget build(BuildContext context) => const Text('');
  @override
  void [!dispose!]() => super.dispose();
  void other() {}
}
''');

  Future<void> test_asyncDisposeBeforeAnotherMember() =>
      assertDiagnosticsInRanges('''
class Controller {
  Future<void> [!dispose!]() async {}
  void other() {}
}
''');

  Future<void> test_disposeLast() => assertNoDiagnostics('''
class Controller {
  void other() {}
  void dispose() {}
}
''');
}
