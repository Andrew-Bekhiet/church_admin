// The parser of the markers has no public library yet:
// [dart-lang/sdk#61889](https://github.com/dart-lang/sdk/issues/61889)
import 'package:analyzer/src/test_utilities/test_code_format.dart';
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:analyzer_testing/utilities/utilities.dart';
import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

abstract class HouseRuleTestBase extends AnalysisRuleTest {
  static const _firstNumberedMarker = '/*[0*/';

  String get ruleSettings => 'true';

  @override
  bool get addFlutterPackageDep => true;

  HouseRule createRule(LintOptionsLoader optionsLoader);

  @override
  void setUp() {
    final houseRule = createRule(LintOptionsLoader(resourceProvider));
    rule = houseRule;
    super.setUp();
    newAnalysisOptionsYamlFile(
      testPackageRootPath,
      '${analysisOptionsContent(rules: [houseRule.name])}\n'
      '${LintOptionsLoader.sectionName}:\n'
      '  ${houseRule.name}: $ruleSettings\n',
    );
  }

  /// Expects a finding at every marked range of [markedContent], and nowhere
  /// else.
  ///
  /// `[!…!]` marks a single range; several are numbered: `/*[0*/…/*0]*/`,
  /// `/*[1*/…/*1]*/`. Beside numbered ranges, `[!` and `!]` are plain Dart code.
  Future<void> assertDiagnosticsInRanges(
    String markedContent, {
    List<Pattern> messageContainsAll = const [],
  }) => assertDiagnosticsInRangesOfFile(
    'lib/test.dart',
    markedContent,
    messageContainsAll: messageContainsAll,
  );

  Future<void> assertDiagnosticsInRangesOfFile(
    String relativePath,
    String markedContent, {
    List<Pattern> messageContainsAll = const [],
  }) {
    final TestCode(:code, :ranges) = TestCode.parse(
      markedContent,
      positionShorthand: false,
      rangeShorthand: !markedContent.contains(_firstNumberedMarker),
    );
    if (ranges.isEmpty) {
      throw ArgumentError(
        'The snippet marks no range. Put [! and !] around the code that the '
        'rule reports, or call assertNoDiagnostics.',
      );
    }
    final file = newFile('$testPackageRootPath/$relativePath', code);

    return assertDiagnosticsInFile(file.path, [
      for (final TestCodeRange(:sourceRange) in ranges)
        lint(
          sourceRange.offset,
          sourceRange.length,
          messageContainsAll: messageContainsAll,
        ),
    ]);
  }
}
