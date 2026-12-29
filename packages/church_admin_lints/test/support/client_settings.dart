import 'dart:convert';
import 'dart:io';

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:yaml/yaml.dart';

/// The settings that the client gives a rule, so that a test holds the rules as
/// the app really has them.
abstract final class ClientSettings {
  static const _path = '../../client/analysis_options.yaml';

  static String of(String ruleName) {
    final options = loadYaml(File(_path).readAsStringSync()) as YamlMap;
    final rules = options[LintOptionsLoader.sectionName] as YamlMap;
    final settings = switch (rules[ruleName]) {
      final YamlMap settings => settings,
      _ => throw StateError('The client does not configure $ruleName'),
    };

    return jsonEncode(settings);
  }
}
