// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/max_file_lines/max_file_lines_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MaxFileLinesTest);
  });
}

@reflectiveTest
class MaxFileLinesTest extends HouseRuleTestBase {
  @override
  String get ruleSettings => '''

    max: 3
    paths: [lib/**]
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      MaxFileLinesRule(optionsLoader: optionsLoader);

  Future<void> test_longerFile() => assertDiagnosticsInRanges(
    '''
[!int!] a = 1;
int b = 2;

int c = 3;
''',
    messageContainsAll: ['3 lines'],
  );

  Future<void> test_fileOfExactlyTheLimit() => assertNoDiagnostics('''
int a = 1;

int b = 2;
''');

  Future<void> test_longerFileOutsideTheConfiguredPaths() async {
    final file = newFile('$testPackageRootPath/tool/numbers.dart', '''
int a = 1;
int b = 2;

int c = 3;
''');
    await assertNoDiagnosticsInFile(file.path);
  }
}
