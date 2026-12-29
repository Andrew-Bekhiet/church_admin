import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_arabic_literals/avoid_arabic_literals_visitor.dart';

class AvoidArabicLiteralsRule extends HouseRule {
  static const lintCode = LintCode(
    'avoid_arabic_literals',
    '{0} is Arabic text in code.',
    correctionMessage:
        "Move the text to the feature's l10n/*.i18n.yaml, run "
        "'fvm dart run slang', and read it through Translations.",
  );

  AvoidArabicLiteralsRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    final visitor = AvoidArabicLiteralsVisitor(this, options);

    registry
      ..addSimpleStringLiteral(this, visitor)
      ..addInterpolationString(this, visitor);
  }
}
