import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

import 'src/dart_package_files.dart';
import 'src/locator_accessors.dart';
import 'src/widget_ref_edits.dart';

/// Makes widgets read providers through their ref: turns the ones that use the
/// service locator into Consumer widgets and rewrites each read.
///
/// Run in client/: `fvm dart run tool/read_providers_through_ref.dart`, then
/// `fvm dart format lib`.
Future<void> main() => ReadProvidersThroughRef(p.current).run();

class ReadProvidersThroughRef {
  static const _riverpod = 'package:flutter_riverpod/flutter_riverpod.dart';
  static const _appPackage = 'package:church_admin/';
  static const _providersUri = 'src/core/providers';

  // Presentation calls these two directly, by the maintainer's ruling.
  static const _keptAccessors = {'AnalyticsService', 'LoggingService'};
  final String _root;

  // A rewritten file imports them all, and the fix for unused imports drops
  // those it does not need.
  late final Set<String> _providerLibraries = {
    '$_appPackage$_providersUri.dart',
    for (final file in Directory(
      p.join(_root, 'lib', _providersUri),
    ).listSync())
      '$_appPackage$_providersUri/${p.basename(file.path)}',
  };

  ReadProvidersThroughRef(this._root);

  Future<void> run() async {
    final lib = p.join(_root, 'lib');
    final collection = AnalysisContextCollection(includedPaths: [lib]);
    final session = collection.contextFor(lib).currentSession;
    final units = <ResolvedUnitResult>[];
    for (final path in DartPackageFiles(_root).handWrittenPathsOf(collection)) {
      final library = await session.getResolvedLibrary(path);
      if (library is ResolvedLibraryResult) units.addAll(library.units);
    }

    final accessors = LocatorAccessors(units, except: _keptAccessors);
    final report = <String>[];
    int rewritten = 0;
    int widgets = 0;
    for (final unit in units) {
      final edits = WidgetRefEdits(unit, accessors)..build();
      report.addAll(edits.leftForHand);
      if (edits.rewrittenReads == 0) continue;

      rewritten += edits.rewrittenReads;
      widgets += edits.convertedWidgets;
      _import(unit, edits);
      File(unit.path).writeAsStringSync(edits.source.applied());
    }
    if (rewritten > 0) {
      DartPackageFiles(
        _root,
      ).applyFixes(['unused_import', 'directives_ordering']);
    }
    stdout.writeln('Rewrote $rewritten reads in $widgets widgets.');
    for (final line in report..sort()) {
      stdout.writeln('  ${p.relative(line, from: _root)}');
    }
  }

  void _import(ResolvedUnitResult unit, WidgetRefEdits edits) {
    final imports = unit.unit.directives.whereType<ImportDirective>();
    final present = {for (final import in imports) import.uri.stringValue};
    final missing = {_riverpod, ..._providerLibraries}.difference(present);
    if (missing.isEmpty) return;

    final offset = imports.isEmpty ? 0 : imports.last.end;
    edits.source.insert(
      offset,
      [for (final uri in missing) "\nimport '$uri';"].join(),
    );
  }
}
