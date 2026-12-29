import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_date_time_now_in_tests/avoid_date_time_now_in_tests_visitor.dart';

class AvoidDateTimeNowInTestsRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_date_time_now_in_tests',
    'A test reads the clock with DateTime.now().',
    correctionMessage: 'Use a fixed date, in UTC for wire-format fixtures.',
  );

  AvoidDateTimeNowInTestsRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    if (!options.covers(context.definingUnit.file.path)) return;

    registry.addInstanceCreationExpression(
      this,
      AvoidDateTimeNowInTestsVisitor(this),
    );
  }
}
