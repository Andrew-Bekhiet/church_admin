import 'package:path/path.dart' as p;

class MovePlan {
  static const _separator = ' -> ';
  static const _emptiedFolderKeyword = 'empties ';
  static const _libRoot = 'lib/src';
  static const _testRoot = 'test/src';
  static const _generatedSuffixes = ['.g.dart', '.freezed.dart'];
  static const _testSuffixes = ['_test.dart', '_test.mocks.dart'];

  static Iterable<String> _trackedFilesAt(String path, Set<String> tracked) =>
      tracked.contains(path)
      ? [path]
      : tracked.where((file) => p.posix.isWithin(path, file));

  static Iterable<(String, String)> _companionsOf(String from, String to) {
    if (!from.endsWith('.dart')) return const [];
    final fromStem = p.posix.withoutExtension(from);
    final toStem = p.posix.withoutExtension(to);
    final mirrorsLib =
        p.posix.isWithin(_libRoot, from) && p.posix.isWithin(_libRoot, to);

    return [
      for (final suffix in _generatedSuffixes)
        ('$fromStem$suffix', '$toStem$suffix'),
      if (mirrorsLib)
        for (final suffix in _testSuffixes)
          (
            _mirroredInTests('$fromStem$suffix'),
            _mirroredInTests('$toStem$suffix'),
          ),
    ];
  }

  static String _mirroredInTests(String libPath) =>
      p.posix.join(_testRoot, p.posix.relative(libPath, from: _libRoot));

  final Map<String, String> moves;
  final List<String> requestedSources;
  final List<String> _emptiedFolders;
  final List<String> _staleLines;
  final Set<String> _trackedFiles;

  MovePlan._(
    this.moves,
    this.requestedSources,
    this._emptiedFolders,
    this._staleLines,
    this._trackedFiles,
  );

  factory MovePlan.parse(
    List<String> lines, {
    required Set<String> trackedFiles,
  }) {
    final moves = <String, String>{};
    final requestedSources = <String>[];
    final staleLines = <String>[];
    for (final line in lines.where((line) => line.contains(_separator))) {
      final [from, to] = line
          .split(_separator)
          .map((part) => part.trim())
          .toList();
      requestedSources.add(from);
      final sources = _trackedFilesAt(from, trackedFiles);
      if (sources.isEmpty && _trackedFilesAt(to, trackedFiles).isEmpty) {
        staleLines.add('gone: $from (delete or correct its line)');
      }
      for (final source in sources) {
        moves[source] = source == from
            ? to
            : p.posix.join(to, p.posix.relative(source, from: from));
      }
    }
    for (final MapEntry(key: from, value: to) in {...moves}.entries) {
      for (final (companion, destination) in _companionsOf(from, to)) {
        if (trackedFiles.contains(companion)) {
          moves.putIfAbsent(companion, () => destination);
        }
      }
    }

    return MovePlan._(
      moves,
      requestedSources,
      [
        for (final line in lines)
          if (line.startsWith(_emptiedFolderKeyword))
            line.substring(_emptiedFolderKeyword.length).trim(),
      ],
      staleLines,
      trackedFiles,
    );
  }

  /// Why this plan no longer fits the tree. A file of an emptied folder is new
  /// when neither this plan nor one [beside] it moves the file.
  List<String> problemsBeside(Iterable<MovePlan> beside) {
    final planned = {
      ...moves.keys,
      for (final plan in beside) ...plan.moves.keys,
    };

    return [
      ..._staleLines,
      for (final destination in moves.values)
        if (_trackedFiles.contains(destination))
          'taken: $destination (its old file is still there too)',
      for (final folder in _emptiedFolders)
        for (final file in _trackedFilesAt(folder, _trackedFiles))
          if (!planned.contains(file))
            'new: $file (add it to one of the plans in this folder)',
    ];
  }
}
