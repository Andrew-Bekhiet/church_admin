import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/max_file_lines/max_file_lines_visitor.dart';

class MaxFileLinesRule extends HouseRule {
  static const _defaultMaxLines = 420;

  static const lintCode = LintCode(
    'max_file_lines',
    'This file is longer than {0} lines.',
    correctionMessage:
        'Split it by responsibility: one class that changes for one reason.',
  );

  MaxFileLinesRule({required super.optionsLoader}) : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    if (!options.covers(context.definingUnit.file.path)) return;

    registry.addCompilationUnit(
      this,
      MaxFileLinesVisitor(
        this,
        maxLines: switch (options.values['max']) {
          final int max => max,
          _ => _defaultMaxLines,
        },
      ),
    );
  }
}
