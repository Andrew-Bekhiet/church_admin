// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_part_directives/avoid_part_directives_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidPartDirectivesTest);
  });
}

@reflectiveTest
class AvoidPartDirectivesTest extends HouseRuleTestBase {
  @override
  String get ruleSettings => '''

    allowed:
      - lib/sealed/event.dart
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidPartDirectivesRule(optionsLoader: optionsLoader);

  Future<void> test_partOutsideAllowedLibraries() async {
    const directive = "part 'loose_part.dart';";
    newFile('$testPackageRootPath/lib/loose_part.dart', """
part of 'loose.dart';
""");
    final file = newFile('$testPackageRootPath/lib/loose.dart', """
$directive
""");
    await assertDiagnosticsInFile(file.path, [lint(0, directive.length)]);
  }

  Future<void> test_partOfOutsideAllowedLibraries() async {
    const directive = "part of 'loose.dart';";
    newFile('$testPackageRootPath/lib/loose.dart', """
part 'loose_part.dart';
""");
    final file = newFile('$testPackageRootPath/lib/loose_part.dart', """
$directive
""");
    await assertDiagnosticsInFile(file.path, [lint(0, directive.length)]);
  }

  Future<void> test_partInsideAnAllowedLibrary() async {
    final part = newFile('$testPackageRootPath/lib/sealed/opened.dart', """
part of 'event.dart';
""");
    final library = newFile('$testPackageRootPath/lib/sealed/event.dart', """
part 'opened.dart';
""");
    await assertNoDiagnosticsInFile(library.path);
    await assertNoDiagnosticsInFile(part.path);
  }

  Future<void> test_generatedPart() async {
    newFile('$testPackageRootPath/lib/model.g.dart', """
part of 'model.dart';
""");
    final file = newFile('$testPackageRootPath/lib/model.dart', """
part 'model.g.dart';
""");
    await assertNoDiagnosticsInFile(file.path);
  }
}
