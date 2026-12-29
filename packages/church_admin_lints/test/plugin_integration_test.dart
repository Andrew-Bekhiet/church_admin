import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test(
    'dart analyze reports what the settings of a package switch on',
    () async {
      final fixturePackage = await _fixturePackagePath();
      await _runDart(['pub', 'get'], within: fixturePackage);

      final analysis = await _runDart([
        'analyze',
        '--format=json',
      ], within: fixturePackage);

      expect(
        _findingsIn(analysis),
        unorderedEquals([
          'locked_box.dart:1 known_source_folders',
          'locked_box.dart:1 layer_imports',
          'locked_box.dart:1 max_file_lines',
          'locked_box.dart:3 avoid_nested_cascade',
        ]),
        reason: 'dart analyze printed:\n${analysis.stdout}\n${analysis.stderr}',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

Future<String> _fixturePackagePath() async {
  final library = await Isolate.resolvePackageUri(
    Uri.parse('package:church_admin_lints/main.dart'),
  );
  final packageRoot = p.dirname(p.dirname(p.fromUri(library)));

  return p.join(packageRoot, 'test', 'fixture_package');
}

Future<ProcessResult> _runDart(
  List<String> arguments, {
  required String within,
}) => Process.run(
  p.join(p.dirname(Platform.resolvedExecutable), 'dart'),
  arguments,
  workingDirectory: within,
);

List<String> _findingsIn(ProcessResult analysis) {
  final report = jsonDecode(analysis.stdout as String) as Map<String, Object?>;
  final findings = report['diagnostics'] as List<Object?>? ?? const [];

  return [
    for (final finding in findings)
      if (finding case {
        'code': final String rule,
        'location': {
          'file': final String path,
          'range': {'start': {'line': final int line}},
        },
      })
        '${p.basename(path)}:$line $rule',
  ];
}
