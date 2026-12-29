import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:collection/collection.dart';

/// The hand-written Dart files a codemod reads, and the `dart fix` run that
/// tidies the files it wrote.
class DartPackageFiles {
  static const _generatedMarkers = [
    '/__generated__/',
    '.g.dart',
    '.freezed.dart',
    '.mocks.dart',
    'test_bundle.dart',
  ];

  final String root;

  const DartPackageFiles(this.root);

  List<String> handWrittenPathsOf(AnalysisContextCollection collection) =>
      collection.contexts
          .expand((context) => context.contextRoot.analyzedFiles())
          .where(
            (path) =>
                path.endsWith('.dart') && !_generatedMarkers.any(path.contains),
          )
          .sorted();

  void applyFixes(List<String> codes) {
    final arguments = [
      'fix',
      '--apply',
      for (final code in codes) '--code=$code',
    ];
    final result = Process.runSync(
      Platform.resolvedExecutable,
      arguments,
      workingDirectory: root,
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        Platform.resolvedExecutable,
        arguments,
        '${result.stderr}',
      );
    }
  }
}
