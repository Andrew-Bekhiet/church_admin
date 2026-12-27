import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:analyzer_testing/utilities/utilities.dart';
import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

abstract class HouseRuleTestBase extends AnalysisRuleTest {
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

  Future<void> assertLintAt(
    String content,
    String snippet, {
    String startingAfter = '',
    List<Pattern> messageContainsAll = const [],
  }) => assertDiagnostics(content, [
    lint(
      content.indexOf(
        snippet,
        content.indexOf(startingAfter) + startingAfter.length,
      ),
      snippet.length,
      messageContainsAll: messageContainsAll,
    ),
  ]);

  Future<void> assertLintAtFileStart(
    String relativePath,
    String content,
    String snippet, {
    List<Pattern> messageContainsAll = const [],
  }) {
    final file = newFile('$testPackageRootPath/$relativePath', content);

    return assertDiagnosticsInFile(file.path, [
      lint(
        content.indexOf(snippet),
        snippet.length,
        messageContainsAll: messageContainsAll,
      ),
    ]);
  }
}
