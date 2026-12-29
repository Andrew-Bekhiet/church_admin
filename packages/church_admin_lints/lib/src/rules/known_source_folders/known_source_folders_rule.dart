import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/known_source_folders/known_source_folders_visitor.dart';

class KnownSourceFoldersRule extends HouseRule {
  static const lintCode = LintCode(
    'known_source_folders',
    "No rule says what '{0}' may import, because it is in none of the folders "
        'that the layer rules know.',
    correctionMessage:
        "Move it to its feature's domain/, application/, data/, presentation/ "
        'or utils/, or to core/ or app/.',
  );

  KnownSourceFoldersRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) => registry.addCompilationUnit(
    this,
    KnownSourceFoldersVisitor(this, options),
  );
}
