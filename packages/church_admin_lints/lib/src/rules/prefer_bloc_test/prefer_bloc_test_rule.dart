import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/prefer_bloc_test/prefer_bloc_test_visitor.dart';

class PreferBlocTestRule extends HouseRule {
  static const lintCode = LintCode(
    'prefer_bloc_test',
    "'{0}' is built inside a plain test().",
    correctionMessage:
        'Use blocTest, which owns the lifecycle; drive the scenario in act.',
  );

  PreferBlocTestRule({required super.optionsLoader}) : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    registry.addInstanceCreationExpression(this, PreferBlocTestVisitor(this));
  }
}
