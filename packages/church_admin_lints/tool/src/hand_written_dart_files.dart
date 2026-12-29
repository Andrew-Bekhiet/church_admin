import 'dart:io';

import 'package:path/path.dart' as p;

/// The Dart files of a package that a codemod may rewrite.
class HandWrittenDartFiles {
  static const _sourceFolders = ['lib', 'test', 'patrol_test'];
  static const _generatedMarkers = [
    '/__generated__/',
    '.g.dart',
    '.freezed.dart',
    '.mocks.dart',
    'test_bundle.dart',
  ];

  final String packageRoot;

  Iterable<File> get all => [
    for (final folder in _sourceFolders)
      if (Directory(p.join(packageRoot, folder)) case final directory
          when directory.existsSync())
        ...directory.listSync(recursive: true).whereType<File>(),
  ].where((file) => _isHandWritten(file.path));

  const HandWrittenDartFiles(this.packageRoot);

  void rewriteEach(String Function(String source) rewrite) {
    for (final file in all) {
      final source = file.readAsStringSync();
      final rewritten = rewrite(source);
      if (rewritten == source) continue;

      file.writeAsStringSync(rewritten);
      stdout.writeln(p.relative(file.path, from: packageRoot));
    }
  }

  bool _isHandWritten(String path) =>
      path.endsWith('.dart') && !_generatedMarkers.any(path.contains);
}
