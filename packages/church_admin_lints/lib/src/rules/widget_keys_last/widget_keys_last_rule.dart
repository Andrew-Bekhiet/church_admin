import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/widget_keys_last/widget_keys_last_visitor.dart';

class WidgetKeysLastRule extends HouseRule {
  static const lintCode = LintCode(
    'widget_keys_last',
    "'{0}' holds widget keys, which come last in the file.",
    correctionMessage: 'Move the class below every other declaration.',
  );

  WidgetKeysLastRule({required super.optionsLoader}) : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    registry.addCompilationUnit(this, WidgetKeysLastVisitor(this));
  }
}
