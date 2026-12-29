import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/directive_uri_rewrite.dart';
import 'src/move_plan.dart';

/// Moves files by a plan, one `old -> new` per line, with their generated files
/// and their tests, and rewrites the imports. A plan that no longer fits the
/// tree is reported line by line and nothing is moved.
///
/// Run in client/: `fvm dart run tool/move_libraries.dart <plan>`, then
/// `scripts/regenerate_graphql.sh` for the mocks.
Future<void> main(List<String> arguments) =>
    MoveLibraries(p.current, arguments.single).run();

class MoveLibraries {
  static const _scannedDirectories = ['lib', 'test', 'patrol_test', 'tool'];

  final String _root;
  final String _planPath;

  MoveLibraries(this._root, this._planPath);

  Future<void> run() async {
    final trackedFiles = _git([
      'ls-files',
    ]).split('\n').where((path) => path.isNotEmpty).toSet();
    final plan = _planAt(_planPath, trackedFiles);
    final problems = plan.problemsBeside(_plansBesideThisOne(trackedFiles));
    if (problems.isNotEmpty) {
      stderr.writeln('$_planPath does not fit the tree, nothing moved:');
      problems.forEach(stderr.writeln);
      exitCode = 1;

      return;
    }
    if (plan.moves.isEmpty) {
      stdout.writeln('Nothing left to move.');

      return;
    }

    final rewrite = DirectiveUriRewrite(_root, plan.moves);
    int rewritten = 0;
    for (final path in trackedFiles.where(_isScannedDartFile)) {
      final file = File(p.join(_root, path));
      final source = file.readAsStringSync();
      final rewrittenSource = rewrite.rewrittenSourceOf(path, source);
      if (rewrittenSource == source) continue;
      file.writeAsStringSync(rewrittenSource);
      rewritten++;
    }

    for (final MapEntry(key: from, value: to) in plan.moves.entries) {
      Directory(p.dirname(p.join(_root, to))).createSync(recursive: true);
      _git(['mv', from, to]);
    }
    _deleteDirectoriesLeftEmpty(plan.moves.keys.map(p.dirname).toSet());

    stdout.writeln(
      'Moved ${plan.moves.length} files, rewrote directives in $rewritten.',
    );
    _sortDirectives();
    _reportNonDartMentions(plan.requestedSources);
  }

  MovePlan _planAt(String path, Set<String> trackedFiles) => MovePlan.parse(
    File(path).readAsLinesSync(),
    trackedFiles: trackedFiles,
  );

  List<MovePlan> _plansBesideThisOne(Set<String> trackedFiles) => [
    for (final file in File(_planPath).parent.listSync())
      if (file.path.endsWith('.plan') && !p.equals(file.path, _planPath))
        _planAt(file.path, trackedFiles),
  ];

  bool _isScannedDartFile(String path) =>
      path.endsWith('.dart') &&
      _scannedDirectories.any((directory) => p.isWithin(directory, path));

  void _deleteDirectoriesLeftEmpty(Set<String> directories) {
    final deepestFirst = directories.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final relative in deepestFirst) {
      Directory directory = Directory(p.join(_root, relative));
      while (directory.existsSync() && directory.listSync().isEmpty) {
        directory.deleteSync();
        directory = directory.parent;
      }
    }
  }

  void _sortDirectives() {
    final arguments = ['fix', '--apply', '--code=directives_ordering'];
    final result = Process.runSync(
      Platform.resolvedExecutable,
      arguments,
      workingDirectory: _root,
    );
    if (result.exitCode != 0) {
      throw ProcessException(
        Platform.resolvedExecutable,
        arguments,
        '${result.stderr}',
      );
    }
  }

  void _reportNonDartMentions(Iterable<String> requestedSources) {
    final mentions = {
      for (final source in requestedSources)
        ..._gitGrepNonDartFilesMentioning(source),
    };
    if (mentions.isEmpty) return;
    stdout.writeln('Non-Dart files that still name a moved path:');
    mentions.forEach(stdout.writeln);
  }

  Iterable<String> _gitGrepNonDartFilesMentioning(String path) {
    final result = Process.runSync(
      'git',
      [
        'grep',
        '-l',
        '-F',
        path,
        '--',
        ':/',
        ':(exclude,top,glob)**/*.dart',
        ':(exclude,top,glob)**/*.plan',
      ],
      workingDirectory: _root,
    );

    return (result.stdout as String)
        .split('\n')
        .where(
          (line) => line.isNotEmpty,
        );
  }

  String _git(List<String> arguments) {
    final result = Process.runSync('git', arguments, workingDirectory: _root);
    if (result.exitCode != 0) {
      throw ProcessException('git', arguments, '${result.stderr}');
    }

    return result.stdout as String;
  }
}
