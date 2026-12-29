import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/house_rules.dart';

class ChurchAdminLintsPlugin extends Plugin {
  @override
  String get name => LintOptionsLoader.sectionName;

  @override
  void register(PluginRegistry registry) {
    final optionsLoader = LintOptionsLoader(PhysicalResourceProvider.INSTANCE);

    for (final rule in HouseRules.all(optionsLoader)) {
      registry.registerWarningRule(rule);
      for (final fix in rule.fixes) {
        registry.registerFixForRule(rule.code, fix);
      }
    }
  }
}
