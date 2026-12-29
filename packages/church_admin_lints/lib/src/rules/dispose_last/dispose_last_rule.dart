import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/dispose_last/dispose_last_visitor.dart';

class DisposeLastRule extends HouseRule {
  static const lintCode = LintCode(
    'dispose_last',
    'dispose() is the last member of the class.',
    correctionMessage: 'Move dispose() below every other member.',
  );

  DisposeLastRule({required super.optionsLoader}) : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    registry.addClassDeclaration(this, DisposeLastVisitor(this));
  }
}
