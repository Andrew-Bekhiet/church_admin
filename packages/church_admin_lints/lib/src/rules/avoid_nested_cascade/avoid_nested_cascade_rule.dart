import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_nested_cascade/avoid_nested_cascade_visitor.dart';

class AvoidNestedCascadeRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_nested_cascade',
    'A cascade nested inside a larger expression is hard to read.',
    correctionMessage:
        'Make the cascade the whole value of a variable, statement or '
        'argument, or assign it to a local first.',
  );

  AvoidNestedCascadeRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    registry.addCascadeExpression(this, AvoidNestedCascadeVisitor(this));
  }
}
