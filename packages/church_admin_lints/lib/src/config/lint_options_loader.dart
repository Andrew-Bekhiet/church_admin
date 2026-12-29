import 'package:analyzer/file_system/file_system.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

class LintOptionsLoader {
  static const sectionName = 'church_admin_lints';
  static const _optionsFileName = 'analysis_options.yaml';
  static const _pubspecFileName = 'pubspec.yaml';
  static const _maxIncludeDepth = 5;

  final ResourceProvider _resourceProvider;
  final Map<String, _LoadedSection?> _sectionsByOptionsPath = {};
  final Map<String, String?> _optionsPathByDirectory = {};

  LintOptionsLoader(this._resourceProvider);

  RuleOptions ruleOptionsFor(String filePath, String ruleName) {
    final directory = p.dirname(filePath);
    final optionsPath = _optionsPathByDirectory.putIfAbsent(
      directory,
      () => _nearestOptionsPathWithSection(directory),
    );
    final section = optionsPath == null ? null : _sectionAt(optionsPath);
    if (optionsPath == null || section == null) {
      return RuleOptions.disabled(rootDirectory: directory);
    }

    return section.ruleOptions.putIfAbsent(
      ruleName,
      () => RuleOptions.fromSetting(
        rootDirectory: p.dirname(optionsPath),
        setting: section.settings[ruleName],
      ),
    );
  }

  String? _nearestOptionsPathWithSection(String startDirectory) {
    final packageRoot = _nearestPackageRootDirectory(startDirectory);
    if (packageRoot != null) {
      final optionsPath = p.join(packageRoot, _optionsFileName);

      return _sectionAt(optionsPath) == null ? null : optionsPath;
    }

    String directory = startDirectory;
    while (true) {
      final optionsPath = p.join(directory, _optionsFileName);
      if (_sectionAt(optionsPath) != null) return optionsPath;
      final parent = p.dirname(directory);
      if (parent == directory) return null;
      directory = parent;
    }
  }

  String? _nearestPackageRootDirectory(String startDirectory) {
    String directory = startDirectory;
    while (true) {
      if (_resourceProvider
          .getFile(p.join(directory, _pubspecFileName))
          .exists) {
        return directory;
      }
      final parent = p.dirname(directory);
      if (parent == directory) return null;
      directory = parent;
    }
  }

  _LoadedSection? _sectionAt(String optionsPath) {
    final file = _resourceProvider.getFile(optionsPath);
    if (!file.exists) return null;

    final stamp = file.modificationStamp;
    final cached = _sectionsByOptionsPath[optionsPath];
    if (cached != null && cached.modificationStamp == stamp) return cached;

    final settings = _mergedSectionOf(file, includeDepth: 0);
    final loaded = settings == null
        ? null
        : _LoadedSection(modificationStamp: stamp, settings: settings);
    _sectionsByOptionsPath[optionsPath] = loaded;

    return loaded;
  }

  Map<String, Object?>? _mergedSectionOf(
    File file, {
    required int includeDepth,
  }) {
    try {
      final yaml = loadYaml(file.readAsStringSync());
      if (yaml is! YamlMap) return null;
      final section = yaml[sectionName];
      final ownSettings = section is YamlMap ? _plainMapOf(section) : null;
      final include = yaml['include'];
      final includedSettings =
          include is String && includeDepth < _maxIncludeDepth
          ? _includedSectionOf(file, include, includeDepth: includeDepth)
          : null;
      if (ownSettings == null && includedSettings == null) return null;

      return {...?includedSettings, ...?ownSettings};
    } on YamlException {
      return null;
    }
  }

  Map<String, Object?>? _includedSectionOf(
    File includingFile,
    String include, {
    required int includeDepth,
  }) {
    if (include.startsWith('package:')) return null;
    final includedFile = _resourceProvider.getFile(
      p.normalize(p.join(p.dirname(includingFile.path), include)),
    );
    if (!includedFile.exists) return null;

    return _mergedSectionOf(includedFile, includeDepth: includeDepth + 1);
  }

  Map<String, Object?> _plainMapOf(YamlMap map) => {
    for (final MapEntry(:key, :value) in map.entries)
      if (key is String) key: _plainValueOf(value),
  };

  Object? _plainValueOf(Object? value) => switch (value) {
    final YamlMap map => _plainMapOf(map),
    final YamlList list => [for (final item in list) _plainValueOf(item)],
    _ => value,
  };
}

class _LoadedSection {
  final int modificationStamp;
  final Map<String, Object?> settings;
  final Map<String, RuleOptions> ruleOptions = {};

  _LoadedSection({required this.modificationStamp, required this.settings});
}
