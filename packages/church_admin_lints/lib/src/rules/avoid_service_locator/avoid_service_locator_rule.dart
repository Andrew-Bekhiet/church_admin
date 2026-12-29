import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_service_locator/avoid_service_locator_visitor.dart';
import 'package:church_admin_lints/src/rules/avoid_service_locator/shared_accessors.dart';

class AvoidServiceLocatorRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_service_locator',
    "'{0}' reaches the global container.",
    correctionMessage:
        'Take the service as a constructor parameter, or read its provider '
        "through the widget's ref.",
  );

  final Expando<SharedAccessors> _sharedAccessorsByOptions = Expando();

  AvoidServiceLocatorRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    final sharedAccessors = _sharedAccessorsByOptions[options] ??=
        SharedAccessors(options);
    registry.addSimpleIdentifier(
      this,
      AvoidServiceLocatorVisitor(this, options, sharedAccessors),
    );
  }
}
