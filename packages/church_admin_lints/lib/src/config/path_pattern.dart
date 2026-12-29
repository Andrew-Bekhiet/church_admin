class PathPattern {
  static final _capture = RegExp('<([A-Za-z_][A-Za-z0-9_]*)>');

  static String _regExpSourceOf(String pattern) {
    final buffer = StringBuffer();
    int index = 0;
    int braceDepth = 0;
    while (index < pattern.length) {
      final rest = pattern.substring(index);
      final (fragment, consumed) = _translateStartOf(rest, braceDepth > 0);
      braceDepth += switch (rest[0]) {
        '{' => 1,
        '}' => -1,
        _ => 0,
      };
      buffer.write(fragment);
      index += consumed;
    }

    return buffer.toString();
  }

  static (String, int) _translateStartOf(String rest, bool isInsideBraces) {
    if (rest.startsWith('**/')) return ('(?:.*/)?', 3);
    if (rest.startsWith('**')) return ('.*', 2);
    if (_capture.matchAsPrefix(rest) case final match?) {
      return ('(?<${match.group(1)}>[^/]+)', match.end);
    }

    return switch (rest[0]) {
      '*' => ('[^/]*', 1),
      '?' => ('[^/]', 1),
      '{' => ('(?:', 1),
      '}' => (')', 1),
      ',' when isInsideBraces => ('|', 1),
      final other => (RegExp.escape(other), 1),
    };
  }

  final String source;
  final RegExp _regExp;

  PathPattern(this.source) : _regExp = RegExp('^${_regExpSourceOf(source)}\$');

  Map<String, String>? capturesOf(String candidate) {
    final match = _regExp.firstMatch(candidate);
    if (match == null) return null;

    return {
      for (final name in match.groupNames) name: match.namedGroup(name) ?? '',
    };
  }

  bool matches(String candidate) => _regExp.hasMatch(candidate);

  PathPattern withCaptures(Map<String, String> captures) => PathPattern(
    source.replaceAllMapped(
      _capture,
      (match) => captures[match.group(1)] ?? match.group(0) ?? '',
    ),
  );
}
