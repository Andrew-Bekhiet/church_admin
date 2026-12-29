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

  Future<void> test_plainLiteral() => assertDiagnosticsInRanges('''
String greeting = [!'$_arabicWord'!];
''');

  Future<void> test_messageQuotesTheTextSoSurroundingSpacesSurvive() =>
      assertDiagnosticsInRanges(
        '''
String greeting = [!'$_arabicWord '!];
''',
        messageContainsAll: ['"$_arabicWord "'],
      );

  Future<void> test_messageHasNoBackslashesForLineBreaksAndBackslashes() =>
      assertDiagnosticsInRanges(
        '''
String text = [!'$_arabicWord\\n\\\\'!];
''',
        messageContainsAll: ['"$_arabicWord\u21B5\u29F5"'],
      );

  Future<void> test_literalInsideAnArgument() => assertDiagnosticsInRanges('''
String shout() => [!'$_arabicWord'!].toUpperCase();
''');

  Future<void> test_rawAndTripleQuotedLiterals() => assertDiagnosticsInRanges(
    '''
String raw = /*[0*/r'$_arabicWord'/*0]*/;
String triple = /*[1*/"""$_arabicWord"""/*1]*/;
''',
  );

  Future<void> test_eachLiteralPartOfAnInterpolation() =>
      assertDiagnosticsInRanges('''
String greet(String name) =>
    /*[0*/'$_arabicWord /*0]*/\$name/*[1*/ $_arabicWord'/*1]*/;
''');

  Future<void> test_eachPartOfAdjacentStrings() => assertDiagnosticsInRanges(
    '''
String both =
    /*[0*/'$_arabicWord '/*0]*/
    'latin '
    /*[1*/'$_arabicWord'/*1]*/;
''',
  );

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

  Future<void> test_otherFileUnderLib() => assertDiagnosticsInRangesOfFile(
    'lib/ui/label.dart',
    '''
const String label = [!'$_arabicWord'!];
''',
  );
}
