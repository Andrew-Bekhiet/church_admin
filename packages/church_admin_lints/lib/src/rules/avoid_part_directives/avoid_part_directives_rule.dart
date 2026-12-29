import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_part_directives/avoid_part_directives_visitor.dart';

class AvoidPartDirectivesRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_part_directives',
    "'{0}' is only for generated code and the allowed sealed families.",
    correctionMessage: 'Move the declarations into a library of their own.',
  );

  AvoidPartDirectivesRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    if (!options.covers(context.definingUnit.file.path)) return;

    final visitor = AvoidPartDirectivesVisitor(this);
    registry
      ..addPartDirective(this, visitor)
      ..addPartOfDirective(this, visitor);
  }
}
