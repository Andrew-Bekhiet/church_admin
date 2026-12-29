import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_private_widget_classes/avoid_private_widget_classes_visitor.dart';

class AvoidPrivateWidgetClassesRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_private_widget_classes',
    "'{0}' is a private widget class.",
    correctionMessage:
        'Inline it at its single call site when it is under about 100 lines and '
        'holds no state; otherwise make it a public widget in its own file.',
  );

  AvoidPrivateWidgetClassesRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    registry.addClassDeclaration(this, AvoidPrivateWidgetClassesVisitor(this));
  }
}
