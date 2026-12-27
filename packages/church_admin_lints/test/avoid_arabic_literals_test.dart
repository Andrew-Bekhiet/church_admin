// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_arabic_literals/avoid_arabic_literals_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidArabicLiteralsTest);
  });
}

@reflectiveTest
class AvoidArabicLiteralsTest extends HouseRuleTestBase {
  static const _arabicWord = 'مرحبا';

  @override
  String get ruleSettings => '''

    paths:
      - lib/**
    allowed:
      - lib/content/**
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidArabicLiteralsRule(optionsLoader: optionsLoader);

  Future<void> test_plainLiteral() => assertLintAt(
    "String greeting = '$_arabicWord';",
    "'$_arabicWord'",
    messageContainsAll: [_arabicWord],
  );

  Future<void> test_messageQuotesTheTextSoSurroundingSpacesSurvive() =>
      assertLintAt(
        "String greeting = '$_arabicWord ';",
        "'$_arabicWord '",
        messageContainsAll: ['"$_arabicWord "'],
      );

  Future<void> test_messageHasNoBackslashesForLineBreaksAndBackslashes() =>
      assertLintAt(
        "String text = '$_arabicWord\\n\\\\';",
        "'$_arabicWord\\n\\\\'",
        messageContainsAll: ['"$_arabicWord\u21B5\u29F5"'],
      );

  Future<void> test_literalInsideAnArgument() => assertLintAt(
    "String shout() => '$_arabicWord'.toUpperCase();",
    "'$_arabicWord'",
  );

  Future<void> test_rawAndTripleQuotedLiterals() async {
    const content =
        '''
String raw = r'$_arabicWord';
String triple = """$_arabicWord""";
''';
    await assertDiagnostics(content, [
      lint(content.indexOf("r'"), "r'$_arabicWord'".length),
      lint(content.indexOf('"""'), '"""$_arabicWord"""'.length),
    ]);
  }

  Future<void> test_eachLiteralPartOfAnInterpolation() async {
    const content =
        '''
String greet(String name) => '$_arabicWord \$name $_arabicWord';
''';
    await assertDiagnostics(content, [
      lint(content.indexOf("'$_arabicWord"), 1 + _arabicWord.length + 1),
      lint(content.lastIndexOf(' $_arabicWord'), 1 + _arabicWord.length + 1),
    ]);
  }

  Future<void> test_eachPartOfAdjacentStrings() async {
    const content =
        '''
String both =
    '$_arabicWord '
    'latin '
    '$_arabicWord';
''';
    await assertDiagnostics(content, [
      lint(content.indexOf("'$_arabicWord "), _arabicWord.length + 3),
      lint(content.lastIndexOf("'$_arabicWord'"), _arabicWord.length + 2),
    ]);
  }

  Future<void> test_latinLiteral() => assertNoDiagnostics('''
String greeting = 'hello';
''');

  Future<void> test_arabicInAComment() => assertNoDiagnostics('''
// $_arabicWord
String greeting = 'hello';
''');

  Future<void> test_arabicIndicDigitsAreNotArabicScriptText() =>
      assertNoDiagnostics('''
String digits = '١٢';
''');

  Future<void> test_allowedContentFile() async {
    final file = newFile(
      '$testPackageRootPath/lib/content/verses.dart',
      "const String verse = '$_arabicWord';",
    );
    await assertNoDiagnosticsInFile(file.path);
  }

  Future<void> test_generatedFile() async {
    final file = newFile(
      '$testPackageRootPath/lib/strings.g.dart',
      "const String verse = '$_arabicWord';",
    );
    await assertNoDiagnosticsInFile(file.path);
  }

  Future<void> test_fileOutsideTheConfiguredPaths() async {
    final file = newFile(
      '$testPackageRootPath/test/label_test.dart',
      "const String label = '$_arabicWord';",
    );
    await assertNoDiagnosticsInFile(file.path);
  }

  Future<void> test_otherFileUnderLib() async {
    const content = "const String label = '$_arabicWord';";
    final file = newFile('$testPackageRootPath/lib/ui/label.dart', content);
    await assertDiagnosticsInFile(file.path, [
      lint(content.indexOf("'"), _arabicWord.length + 2),
    ]);
  }
}
