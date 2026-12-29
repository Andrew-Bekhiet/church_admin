import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;

import '../src/directive_block.dart';
import '../src/texts/const_removal.dart';
import '../src/texts/source_edits.dart';
import '../src/texts/test_app_collector.dart';

/// Wraps every app a test builds in a `TranslationProvider`, as `main.dart`
/// does, so that its widgets find their texts.
///
/// Run in client/: `fvm dart run tool/l10n/provide_texts_to_test_apps.dart`.
Future<void> main() => ProvideTextsToTestApps(p.current).run();

class ProvideTextsToTestApps {
  static const _textsLibrary =
      'package:church_admin/src/core/l10n/strings.g.dart';

  final String _root;

  ProvideTextsToTestApps(this._root);

  Future<void> run() async {
    final collection = AnalysisContextCollection(
      includedPaths: [p.join(_root, 'test'), p.join(_root, 'patrol_test')],
    );
    final rewritten = <String>[];
    for (final context in collection.contexts) {
      for (final path in context.contextRoot.analyzedFiles()) {
        if (!path.endsWith('.dart') || path.endsWith('.mocks.dart')) continue;
        if (!File(path).readAsStringSync().contains(TestAppCollector.anyName)) {
          continue;
        }

        final unit = await context.currentSession.getResolvedUnit(path);
        if (unit is! ResolvedUnitResult) continue;
        if (_rewrittenSourceOf(unit) case final source?) {
          File(path).writeAsStringSync(source);
          rewritten.add(path);
        }
      }
    }
    if (rewritten.isNotEmpty) {
      Process.runSync(Platform.resolvedExecutable, ['format', ...rewritten]);
    }
    stdout.writeln('Wrapped the apps of ${rewritten.length} test files.');
  }

  String? _rewrittenSourceOf(ResolvedUnitResult unit) {
    final apps = TestAppCollector();
    unit.unit.accept(apps);
    final edits = SourceEdits();
    for (final app in apps.withoutTexts) {
      final start = switch (app.keyword) {
        final keyword? => keyword.next?.offset ?? app.offset,
        null => app.offset,
      };
      edits
        ..removeConstsAround(app)
        ..replace(app.offset, start, '${TestAppCollector.providerName}(child: ')
        ..insert(app.end, ',)');
    }
    if (edits.isEmpty) return null;

    final directives = unit.unit.directives
        .whereType<NamespaceDirective>()
        .toList();

    return DirectiveBlock(edits.appliedTo(unit.content), directives).rebuilt(
      directives,
      {
        (uri: _textsLibrary, isExport: false, text: "import '$_textsLibrary';"),
      },
    );
  }
}
