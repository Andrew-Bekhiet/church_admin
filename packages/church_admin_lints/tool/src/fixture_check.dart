import 'dart:io';

import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/house_rules.dart';
import 'package:path/path.dart' as p;

import 'expected_diagnostic.dart';
import 'reported_diagnostic.dart';

class FixtureCheck {
  final String fixturesDirectory;

  const FixtureCheck(this.fixturesDirectory);

  Future<bool> run() async {
    final ruleNames = {
      for (final rule in HouseRules.all(
        LintOptionsLoader(PhysicalResourceProvider.INSTANCE),
      ))
        rule.name,
    };
    final expected = _expectedDiagnostics().toList();
    final reported = [
      for (final diagnostic in await _reportedDiagnostics())
        if (ruleNames.contains(diagnostic.ruleName)) diagnostic,
    ];

    final missing = [
      for (final expectation in expected)
        if (!reported.any(expectation.isMetBy)) expectation,
    ];
    final unexpected = [
      for (final diagnostic in reported)
        if (!expected.any((expectation) => expectation.isMetBy(diagnostic)))
          diagnostic,
    ];

    for (final expectation in missing) {
      stdout.writeln('MISSING     $expectation');
    }
    for (final diagnostic in unexpected) {
      stdout.writeln('UNEXPECTED  $diagnostic');
    }
    final coveredRules = {
      for (final expectation in expected) expectation.ruleName,
    };
    for (final ruleName in ruleNames.difference(coveredRules)) {
      stdout.writeln('NO FIXTURE  $ruleName');
    }
    stdout.writeln(
      '${expected.length} expected, ${reported.length} reported, '
      '${missing.length} missing, ${unexpected.length} unexpected.',
    );

    return missing.isEmpty &&
        unexpected.isEmpty &&
        ruleNames.difference(coveredRules).isEmpty;
  }

  Iterable<ExpectedDiagnostic> _expectedDiagnostics() sync* {
    final dartFiles = Directory(fixturesDirectory)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.contains('${p.separator}.dart_tool'));
    for (final file in dartFiles) {
      yield* ExpectedDiagnostic.parse(
        p.normalize(file.absolute.path),
        file.readAsLinesSync(),
      );
    }
  }

  Future<List<ReportedDiagnostic>> _reportedDiagnostics() async {
    final result = await Process.run(Platform.resolvedExecutable, [
      'analyze',
      '--format=machine',
      fixturesDirectory,
    ]);
    final output = '${result.stdout}\n${result.stderr}';

    return [
      for (final line in output.split('\n'))
        ?ReportedDiagnostic.fromMachineLine(line.trim()),
    ];
  }
}
