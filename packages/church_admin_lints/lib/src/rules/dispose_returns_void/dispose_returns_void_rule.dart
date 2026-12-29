import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/dispose_returns_void/dispose_returns_void_visitor.dart';

class DisposeReturnsVoidRule extends HouseRule {
  static const lintCode = LintCode(
    'dispose_returns_void',
    'This dispose() overrides a void dispose(), so the framework does not '
        'wait for it.',
    correctionMessage:
        'Return void, keep it synchronous and close sinks with '
        'unawaited(x.close()).',
  );

  DisposeReturnsVoidRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    registry.addMethodDeclaration(this, DisposeReturnsVoidVisitor(this));
  }
}
