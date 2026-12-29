import 'package:yaml/yaml.dart';

/// What the texts alone do not say about a feature's move: which key a file
/// means when several hold the same text, which files cannot rely on a
/// `TranslationProvider` above them, and which texts stay in the code.
class TextPlan {
  final Map<String, Map<String, String>> _keysByPath;
  final Set<String> _globalReaders;
  final Set<String> _stayingTexts;

  const TextPlan.empty()
    : _keysByPath = const {},
      _globalReaders = const {},
      _stayingTexts = const {};

  factory TextPlan.parse(String source) {
    final plan = loadYaml(source);
    if (plan is! YamlMap) return const TextPlan.empty();

    return TextPlan._(
      {
        if (plan['keys'] case final YamlMap keys)
          for (final MapEntry(key: path, :value) in keys.entries)
            if (value is YamlMap)
              '$path': {
                for (final MapEntry(key: text, value: key) in value.entries)
                  '$text': '$key',
              },
      },
      {
        if (plan['global'] case final YamlMap readers)
          for (final path in readers.keys) '$path',
      },
      {
        if (plan['stays'] case final YamlMap stays)
          for (final text in stays.keys) '$text',
      },
    );
  }

  TextPlan._(this._keysByPath, this._globalReaders, this._stayingTexts);

  bool readsGlobalTexts(String path) => _globalReaders.contains(path);

  bool stays(String template, {required String path}) =>
      _stayingTexts.contains(template) || _stayingTexts.contains(path);

  /// The key chosen for [template] in the file at [path] inside the feature, or
  /// for the nearest directory above it.
  String? keyFor(String template, {required String path}) {
    final parts = path.split('/');
    for (int length = parts.length; length >= 0; length--) {
      final prefix = parts.take(length).join('/');
      if (_keysByPath[prefix.isEmpty ? '.' : prefix]?[template]
          case final key?) {
        return key;
      }
    }

    return null;
  }
}
