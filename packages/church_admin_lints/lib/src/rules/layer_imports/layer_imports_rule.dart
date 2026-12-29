import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/layer_imports/layer_imports_visitor.dart';
import 'package:church_admin_lints/src/rules/layer_imports/layer_rule.dart';

class LayerImportsRule extends HouseRule {
  static const lintCode = LintCode(
    'layer_imports',
    "This import breaks the layer rule '{0}': '{2}' matches '{1}'.",
    correctionMessage:
        'Depend on a lower layer, or move the code to the layer it belongs to.',
  );

  final Expando<List<LayerRule>> _layerRulesByOptions = Expando();

  LayerImportsRule({required super.optionsLoader}) : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    final layerRules = _layerRulesByOptions[options] ??= [
      for (final entry in options.values['rules'] as List<Object?>? ?? const [])
        if (entry is Map<String, Object?>) LayerRule.fromJson(entry),
    ];
    if (layerRules.isEmpty) return;

    final visitor = LayerImportsVisitor(this, options, layerRules);
    registry
      ..addImportDirective(this, visitor)
      ..addExportDirective(this, visitor);
  }
}
