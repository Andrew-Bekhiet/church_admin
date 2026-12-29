import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/copy_every_form_field/copy_every_form_field_visitor.dart';

class CopyEveryFormFieldRule extends HouseRule {
  static const lintCode = LintCode(
    'copy_every_form_field',
    "'{0}' is {1}",
    correctionMessage:
        'Pass every field to registerFields, and read each one in the method '
        'that returns what the form edits.',
  );

  CopyEveryFormFieldRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    if (!options.covers(context.definingUnit.file.path)) return;

    registry.addClassDeclaration(
      this,
      CopyEveryFormFieldVisitor(
        this,
        copyingMethods: RuleOptions.stringsAt(
          options.values,
          'copying_methods',
        ),
        savedApart: RuleOptions.stringsAt(options.values, 'saved_apart'),
      ),
    );
  }
}
