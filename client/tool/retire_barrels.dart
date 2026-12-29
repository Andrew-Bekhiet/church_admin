import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/session.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

import 'src/barrel_tree.dart';
import 'src/library_rewrite.dart';

/// Makes every file import the libraries that declare what it uses, drops the
/// exports of app libraries and deletes the files that held nothing else.
///
/// Run in client/: `fvm dart run tool/retire_barrels.dart`, then
/// `scripts/regenerate_graphql.sh` for the mocks.
Future<void> main() => RetireBarrels(p.current).run();

class RetireBarrels {
  static const _scannedDirectories = ['lib', 'test', 'patrol_test'];
  static const _generatedMarkers = [
    '/__generated__/',
    '.g.dart',
    '.freezed.dart',
    '.mocks.dart',
    'test_bundle.dart',
  ];

  static bool _isBarrel(SomeParsedUnitResult result) =>
      result is ParsedUnitResult &&
      result.unit.declarations.isEmpty &&
      result.unit.directives.any((directive) => directive is ExportDirective) &&
      result.unit.directives.every(
        (directive) =>
            directive is ExportDirective || directive is LibraryDirective,
      );

  static bool _exportsAppLibrary(SomeParsedUnitResult result) =>
      result is ParsedUnitResult &&
      result.unit.directives
          .whereType<ExportDirective>()
          .map((export) => export.uri.stringValue ?? '')
          .any(
            (uri) =>
                uri.startsWith(BarrelTree.appPackage) || !uri.contains(':'),
          );

  final String _root;

  String get _libDirectory => p.join(_root, 'lib');

  RetireBarrels(this._root);

  Future<void> run() async {
    final libDirectory = _libDirectory;
    final collection = AnalysisContextCollection(
      includedPaths: [
        for (final directory in _scannedDirectories) p.join(_root, directory),
      ],
    );
    final session = collection.contextFor(libDirectory).currentSession;
    final paths = _handWrittenDartFilesIn(collection);
    final barrelPaths = _librariesWhere(_isBarrel, paths, session);
    final exporterPaths = _librariesWhere(_exportsAppLibrary, paths, session);
    if (barrelPaths.isEmpty && exporterPaths.isEmpty) {
      stdout.writeln('No barrels left.');

      return;
    }

    final tree = BarrelTree({
      for (final path in {...barrelPaths, ...exporterPaths})
        '${BarrelTree.appPackage}${p.url.joinAll(p.split(p.relative(path, from: libDirectory)))}',
    });
    final rewrites = <String, String>{};
    int removed = 0;
    int added = 0;
    for (final path in paths.where((path) => !barrelPaths.contains(path))) {
      final result = await session.getResolvedLibrary(path);
      if (result is! ResolvedLibraryResult) continue;
      if (LibraryRewrite(result, tree).rewrite() case final rewrite?) {
        rewrites[path] = rewrite.source;
        removed += rewrite.removed;
        added += rewrite.added;
      }
    }
    for (final MapEntry(key: path, value: source) in rewrites.entries) {
      File(path).writeAsStringSync(source);
    }
    for (final path in barrelPaths) {
      File(path).deleteSync();
    }
    stdout.writeln(
      'Rewrote ${rewrites.length} libraries ($removed directives '
      'replaced by $added), deleted ${barrelPaths.length} barrels.',
    );
  }

  List<String> _handWrittenDartFilesIn(AnalysisContextCollection collection) {
    return [
      for (final context in collection.contexts)
        for (final path in context.contextRoot.analyzedFiles())
          if (path.endsWith('.dart') && !_generatedMarkers.any(path.contains))
            path,
    ]..sort();
  }

  Set<String> _librariesWhere(
    bool Function(SomeParsedUnitResult) matches,
    List<String> paths,
    AnalysisSession session,
  ) {
    return {
      for (final path in paths)
        if (p.isWithin(_libDirectory, path) &&
            matches(session.getParsedUnit(path)))
          path,
    };
  }
}
