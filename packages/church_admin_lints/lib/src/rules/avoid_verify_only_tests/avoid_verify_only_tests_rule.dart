import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_verify_only_tests/avoid_verify_only_tests_visitor.dart';

class AvoidVerifyOnlyTestsRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_verify_only_tests',
    "This test only verifies calls on '{0}'; it passes whatever the user gets.",
    correctionMessage:
        'Expect the state, the screen, the request or the stored value the test '
        'is named after.',
  );

  AvoidVerifyOnlyTestsRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    if (!options.covers(context.definingUnit.file.path)) return;

    registry.addMethodInvocation(
      this,
      AvoidVerifyOnlyTestsVisitor(
        this,
        edges: RuleOptions.stringsAt(options.values, 'edges'),
      ),
    );
  }
}
