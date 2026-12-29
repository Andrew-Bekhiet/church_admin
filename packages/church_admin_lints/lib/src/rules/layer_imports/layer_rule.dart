import 'package:church_admin_lints/src/config/path_pattern.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';

class LayerRule {
  final String name;
  final List<PathPattern> from;
  final List<PathPattern> exceptFrom;
  final List<PathPattern> mustNotImport;
  final List<PathPattern> except;

  LayerRule({
    required this.name,
    required this.from,
    required this.exceptFrom,
    required this.mustNotImport,
    required this.except,
  });

  factory LayerRule.fromJson(Map<String, Object?> json) {
    final from = RuleOptions.stringsAt(json, 'from');
    final mustNotImport = RuleOptions.stringsAt(json, 'must_not_import');

    return LayerRule(
      name: switch (json['name']) {
        final String name => name,
        _ => '${from.join(', ')} must not import ${mustNotImport.join(', ')}',
      },
      from: from.map(PathPattern.new).toList(),
      exceptFrom: RuleOptions.stringsAt(
        json,
        'except_from',
      ).map(PathPattern.new).toList(),
      mustNotImport: mustNotImport.map(PathPattern.new).toList(),
      except: RuleOptions.stringsAt(
        json,
        'except',
      ).map(PathPattern.new).toList(),
    );
  }

  PathPattern? forbiddenPatternMatching({
    required String importingPath,
    required List<String> importedCandidates,
  }) {
    if (exceptFrom.any((importer) => importer.matches(importingPath))) {
      return null;
    }
    for (final importer in from) {
      final captures = importer.capturesOf(importingPath);
      if (captures == null) continue;

      final allowed = [
        for (final pattern in except) pattern.withCaptures(captures),
      ];
      final isAllowed = importedCandidates.any(
        (candidate) => allowed.any((pattern) => pattern.matches(candidate)),
      );
      if (isAllowed) continue;

      for (final forbidden in mustNotImport) {
        final resolved = forbidden.withCaptures(captures);
        if (importedCandidates.any(resolved.matches)) return resolved;
      }
    }

    return null;
  }
}
