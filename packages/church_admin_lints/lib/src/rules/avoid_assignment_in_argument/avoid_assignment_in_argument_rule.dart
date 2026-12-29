import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_assignment_in_argument/avoid_assignment_in_argument_visitor.dart';

class AvoidAssignmentInArgumentRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_assignment_in_argument',
    'Assignment inside an argument.',
    correctionMessage: 'Assign in its own statement first, or in setUp for a shared test fake.',
  );

  AvoidAssignmentInArgumentRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    registry.addAssignmentExpression(
      this,
      AvoidAssignmentInArgumentVisitor(this),
    );
  }
}
