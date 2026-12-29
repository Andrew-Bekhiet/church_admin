import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/prefer_enum_over_string_literals/prefer_enum_over_string_literals_visitor.dart';

class PreferEnumOverStringLiteralsRule extends HouseRule {
  static const lintCode = LintCode(
    'prefer_enum_over_string_literals',
    'String literals stand in for a closed set of values.',
    correctionMessage:
        'Give the values a type: an enum or sealed class that owns this '
        'behaviour.',
  );

  PreferEnumOverStringLiteralsRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    if (!options.covers(context.definingUnit.file.path)) return;

    final visitor = PreferEnumOverStringLiteralsVisitor(this);
    registry
      ..addConstantPattern(this, visitor)
      ..addBinaryExpression(this, visitor)
      ..addSetOrMapLiteral(this, visitor);
  }
}
