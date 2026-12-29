import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_finders_by_content/avoid_finders_by_content_visitor.dart';

class AvoidFindersByContentRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_finders_by_content',
    "'find.{0}' finds a widget by what it shows.",
    correctionMessage:
        "Find it by a member of the widget's <Widget>Keys companion.",
  );
  static const _defaultFinders = [
    'text',
    'textContaining',
    'widgetWithText',
    'byIcon',
    'widgetWithIcon',
    'byTooltip',
  ];

  AvoidFindersByContentRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    final configured = RuleOptions.stringsAt(options.values, 'finders');
    registry.addMethodInvocation(
      this,
      AvoidFindersByContentVisitor(
        this,
        finders: {...configured.isEmpty ? _defaultFinders : configured},
      ),
    );
  }
}
