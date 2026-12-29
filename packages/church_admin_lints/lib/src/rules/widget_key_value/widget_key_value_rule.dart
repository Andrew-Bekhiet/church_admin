import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/widget_key_value/fixes/record_widget_key_fix.dart';
import 'package:church_admin_lints/src/rules/widget_key_value/widget_key_value_visitor.dart';

class WidgetKeyValueRule extends HouseRule {
  static const lintCode = LintCode(
    'widget_key_value',
    '{0}',
    correctionMessage:
        'Give each key the value ValueKey((<Widget>Keys, #member, …)) inside '
        'a <Widget>Keys companion that extends WidgetKeys.',
  );

  @override
  List<FixGenerator> get fixes => const [RecordWidgetKeyFix.new];

  WidgetKeyValueRule({required super.optionsLoader}) : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    final visitor = WidgetKeyValueVisitor(this);
    registry
      ..addClassDeclaration(this, visitor)
      ..addInstanceCreationExpression(this, visitor);
  }
}
