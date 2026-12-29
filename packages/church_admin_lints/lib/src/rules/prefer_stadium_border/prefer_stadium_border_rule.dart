import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/prefer_stadium_border/prefer_stadium_border_visitor.dart';

class PreferStadiumBorderRule extends HouseRule {
  static const lintCode = LintCode(
    'prefer_stadium_border',
    'A radius of {0} approximates a stadium shape.',
    correctionMessage: 'Use ShapeDecoration(shape: StadiumBorder()).',
  );
  static const _defaultMinimumRadius = 100;

  PreferStadiumBorderRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    final minimumRadius = switch (options.values['minimum_radius']) {
      final num radius => radius,
      _ => _defaultMinimumRadius,
    };
    registry.addInstanceCreationExpression(
      this,
      PreferStadiumBorderVisitor(this, minimumRadius: minimumRadius),
    );
  }
}
