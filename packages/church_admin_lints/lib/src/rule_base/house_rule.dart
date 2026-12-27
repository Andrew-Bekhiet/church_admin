import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';

typedef FixGenerator = CorrectionProducer<ParsedUnitResult> Function({
  required CorrectionProducerContext context,
});

abstract class HouseRule extends AnalysisRule {
  final LintOptionsLoader optionsLoader;
  final LintCode code;

  @override
  LintCode get diagnosticCode => code;

  List<FixGenerator> get fixes => const [];

  HouseRule({required this.code, required this.optionsLoader})
    : super(name: code.lowerCaseName, description: code.problemMessage);

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final options = optionsLoader.ruleOptionsFor(
      context.definingUnit.file.path,
      name,
    );
    if (!options.isEnabled) return;
    registerVisitors(registry, context, options);
  }

  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  );
}
