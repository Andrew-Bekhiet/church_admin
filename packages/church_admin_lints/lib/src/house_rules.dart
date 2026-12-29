import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_nested_cascade/avoid_nested_cascade_rule.dart';

abstract final class HouseRules {
  static List<HouseRule> all(LintOptionsLoader optionsLoader) => [
    AvoidNestedCascadeRule(optionsLoader: optionsLoader),
  ];
}
