import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:path/path.dart' as p;

import 'src/dart_package_files.dart';
import 'src/locator_accessors.dart';
import 'src/test_container_edits.dart';

/// Makes each test read services from the container that it set up, or pass a
/// fake when it set none up, instead of the service locator.
///
/// Run in client/: `fvm dart run tool/read_own_container_in_tests.dart`, then
/// `fvm dart format test`.
Future<void> main() => ReadOwnContainerInTests(p.current).run();

class ReadOwnContainerInTests {
  final String _root;

  ReadOwnContainerInTests(this._root);

  Future<void> run() async {
    final test = p.join(_root, 'test');
    final collection = AnalysisContextCollection(
      includedPaths: [p.join(_root, 'lib'), test],
    );
    final session = collection.contextFor(test).currentSession;
    final units = <ResolvedUnitResult>[];
    for (final path in DartPackageFiles(_root).handWrittenPathsOf(collection)) {
      final library = await session.getResolvedLibrary(path);
      if (library is ResolvedLibraryResult) units.addAll(library.units);
    }

    final accessors = LocatorAccessors(units, except: const {});
    final report = <String>[];
    int rewritten = 0;
    int files = 0;
    for (final unit in units.where((unit) => p.isWithin(test, unit.path))) {
      final edits = TestContainerEdits(unit, accessors, testRoot: test)
        ..build();
      report.addAll(edits.leftForHand);
      if (edits.rewrittenReads == 0) continue;

      rewritten += edits.rewrittenReads;
      files++;
      File(unit.path).writeAsStringSync(edits.source.applied());
    }
    if (rewritten > 0) {
      DartPackageFiles(
        _root,
      ).applyFixes(['unused_import', 'directives_ordering']);
    }
    stdout.writeln('Rewrote $rewritten reads in $files files.');
    for (final line in report..sort()) {
      stdout.writeln('  ${p.relative(line, from: _root)}');
    }
  }
}
