import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_returning_closures/avoid_returning_closures_visitor.dart';

class AvoidReturningClosuresRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_returning_closures',
    '{0} returns a closure, so its work happens later and somewhere else.',
    correctionMessage: 'Do the work in the function and pass it as a callback where one is needed, or return a value that says what to do.',
  );

  AvoidReturningClosuresRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    registry.addFunctionExpression(
      this,
      AvoidReturningClosuresVisitor(this),
    );
  }
}
