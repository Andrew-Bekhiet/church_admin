import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/fixture_check.dart';

Future<void> main() async {
  final fixtures = p.normalize(
    p.join(p.dirname(Platform.script.toFilePath()), 'fixtures'),
  );
  final passed = await FixtureCheck(fixtures).run();
  exitCode = passed ? 0 : 1;
}
