import 'package:glob/glob.dart';
import 'package:path/path.dart' as p;

class RuleOptions {
  static List<String> stringsAt(Map<String, Object?> values, String key) =>
      switch (values[key]) {
        final List<Object?> list => list.whereType<String>().toList(),
        final String single => [single],
        _ => const [],
      };

  static List<Glob> _globsAt(Map<String, Object?> values, String key) => [
    for (final pattern in stringsAt(values, key))
      Glob(pattern, context: p.posix),
  ];

  final String rootDirectory;
  final bool isEnabled;
  final Map<String, Object?> values;
  final List<Glob> _paths;
  final List<Glob> _allowed;

  RuleOptions({
    required this.rootDirectory,
    required this.isEnabled,
    required this.values,
  }) : _paths = _globsAt(values, 'paths'),
       _allowed = _globsAt(values, 'allowed');

  factory RuleOptions.fromSetting({
    required String rootDirectory,
    required Object? setting,
  }) => switch (setting) {
    final Map<String, Object?> values => RuleOptions(
      rootDirectory: rootDirectory,
      isEnabled: values['enabled'] != false,
      values: values,
    ),
    true => RuleOptions(
      rootDirectory: rootDirectory,
      isEnabled: true,
      values: const {},
    ),
    _ => RuleOptions.disabled(rootDirectory: rootDirectory),
  };

  RuleOptions.disabled({required this.rootDirectory})
    : isEnabled = false,
      values = const {},
      _paths = const [],
      _allowed = const [];

  /// Whether the rule looks at [filePath]: it is in `paths`, or no `paths` are
  /// set, and it is not `allowed`.
  bool covers(String filePath) {
    final relativePath = relativePathOf(filePath);
    if (_allowed.any((glob) => glob.matches(relativePath))) return false;

    return _paths.isEmpty || _paths.any((glob) => glob.matches(relativePath));
  }

  String relativePathOf(String filePath) {
    final relative = p.isWithin(rootDirectory, filePath)
        ? p.relative(filePath, from: rootDirectory)
        : filePath;

    return p.posix.joinAll(p.split(relative));
  }
}
