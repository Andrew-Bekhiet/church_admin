import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:path/path.dart' as p;

import 'src/constructor_parameter_scan.dart';
import 'src/dart_package_files.dart';
import 'src/hoist_candidate.dart';
import 'src/hoist_edits.dart';
import 'src/hoist_plan.dart';

/// Turns every constructor default that falls back to the service locator into
/// a required parameter, and gives each caller the argument it left out.
///
/// Run in client/: `fvm dart run tool/hoist_locator_defaults.dart`, then
/// `fvm dart format lib test patrol_test`.
Future<void> main() => HoistLocatorDefaults(p.current).run();

class HoistLocatorDefaults {
  static const _scannedDirectories = ['lib', 'test', 'patrol_test'];
  final String _root;

  HoistLocatorDefaults(this._root);

  Future<void> run() async {
    final collection = AnalysisContextCollection(
      includedPaths: [
        for (final directory in _scannedDirectories) p.join(_root, directory),
      ],
    );
    final session = collection.contextFor(p.join(_root, 'lib')).currentSession;
    final candidates = <HoistCandidate>[];
    final residue = <String, String>{};
    final callSites = <String, List<CallSite>>{};
    final definingUnits = <String, ResolvedUnitResult>{};
    for (final path in DartPackageFiles(_root).handWrittenPathsOf(collection)) {
      final library = await session.getResolvedLibrary(path);
      if (library is! ResolvedLibraryResult) continue;

      definingUnits[path] = library.units.firstWhere((unit) => unit.isLibrary);
      for (final unit in library.units) {
        final scan = ConstructorParameterScan(unit);
        unit.unit.accept(scan);
        candidates.addAll(scan.candidates);
        residue.addAll(scan.residue);
        scan.callSites.forEach(
          (key, sites) => (callSites[key] ??= []).addAll(sites),
        );
      }
    }

    final plan = HoistPlan(candidates, callSites)..settle();
    final edits = HoistEdits(plan)..build(definingUnits);
    for (final MapEntry(key: path, value: sourceEdits) in edits.edits.entries) {
      File(path).writeAsStringSync(sourceEdits.applied());
    }
    if (edits.edits.isNotEmpty) {
      DartPackageFiles(_root).applyFixes([
        'unused_import',
        'directives_ordering',
        'prefer_const_constructors_in_immutables',
      ]);
    }
    _report(plan, edits, residue);
  }

  void _report(
    HoistPlan plan,
    HoistEdits edits,
    Map<String, String> residue,
  ) {
    final hoisted = plan.hoisted.toList();
    final seeds = hoisted.where((candidate) => candidate.fallback != null);
    stdout
      ..writeln(
        'Hoisted ${seeds.length} defaulted parameters and '
        '${hoisted.length - seeds.length} parameters forwarding to them.',
      )
      ..writeln(
        'Inserted ${edits.inserted} arguments, replaced ${edits.replacedNulls} '
        'null arguments, folded ${edits.folded} initializers into '
        'initializing formals, added ${edits.importsAdded} imports, '
        'rewrote ${edits.edits.length} files.',
      );
    final blockedSeeds = {
      for (final candidate in plan.blockedSeeds)
        candidate.location: plan.blocked[candidate.key],
    };
    final left = {...residue, ...blockedSeeds};
    if (left.isEmpty) return;

    stdout.writeln('Left for a hand edit (${left.length}):');
    for (final location in left.keys.toList()..sort()) {
      stdout.writeln(
        '  ${p.relative(location, from: _root)}: ${left[location]}',
      );
    }
  }
}
