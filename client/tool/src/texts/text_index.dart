import 'package:yaml/yaml.dart';

typedef TextEntry = ({String path, List<TextParameter> parameters});
typedef TextParameter = ({String name, String type});

/// The texts of one enum, one per value: `label(context=Gender, param=gender)`.
typedef EnumTexts = ({
  String enumName,
  String parameter,
  String path,
  Map<String, String> templates,
});

/// Finds the key of a text in `*.i18n.yaml` files. A template is the text with
/// every parameter written `{}`.
class TextIndex {
  static final _parameter = RegExp(r'\$\{(\w+)(?::\s*([^}]*))?\}|\$(\w+)');
  static final _modifiers = RegExp(r'\((.*)\)$');

  final Map<String, List<TextEntry>> _entriesByTemplate = {};
  final List<EnumTexts> enumTexts = [];

  TextIndex(Map<String, String> yamlByNamespace) {
    for (final MapEntry(key: namespace, value: source)
        in yamlByNamespace.entries) {
      if (loadYaml(source) case final YamlMap texts) _add(namespace, texts);
    }
  }

  List<TextEntry> entriesOf(String template) =>
      _entriesByTemplate[template] ?? const [];

  void _add(String path, YamlMap node) {
    for (final MapEntry(:key, :value) in node.entries) {
      final name = '$key'.replaceFirst(_modifiers, '');
      final childPath = '$path.$name';
      final modifiers = _modifiersOf('$key');
      switch (value) {
        case _ when name == '@@types':
          break;

        case YamlMap() when modifiers.containsKey('context'):
          enumTexts.add((
            enumName: modifiers['context'] ?? '',
            parameter: modifiers['param'] ?? 'context',
            path: childPath,
            templates: {
              for (final MapEntry(key: names, value: text) in value.entries)
                for (final name in '$names'.split(','))
                  name.trim(): _templateOf('$text'),
            },
          ));

        case YamlMap() when modifiers.isEmpty:
          _add(childPath, value);

        case YamlMap() || YamlList():
          break;

        case _ when modifiers.isEmpty:
          _entriesByTemplate.putIfAbsent(_templateOf('$value'), () => []).add((
            path: childPath,
            parameters: [
              for (final match in _parameter.allMatches('$value'))
                (
                  name: match[1] ?? match[3] ?? '',
                  type: match[2] ?? 'Object',
                ),
            ],
          ));
      }
    }
  }

  String _templateOf(String text) => text.replaceAll(_parameter, '{}');

  Map<String, String> _modifiersOf(String key) => {
    if (_modifiers.firstMatch(key)?[1] case final modifiers?)
      for (final modifier in modifiers.split(','))
        modifier.split('=').first.trim(): modifier.split('=').last.trim(),
  };
}
