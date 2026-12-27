import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/session.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

import '../src/directive_block.dart';
import '../src/texts/arabic_literal.dart';
import '../src/texts/enum_label_move.dart';
import '../src/texts/enum_labels_read_in_presentation.dart';
import '../src/texts/label_read.dart';
import '../src/texts/source_edits.dart';
import '../src/texts/text_index.dart';
import '../src/texts/text_plan.dart';
import '../src/texts/unit_text_move.dart';

/// Replaces the Arabic literals of features by reads of the key that holds the
/// same text in their `l10n/*.i18n.yaml`, and lists the literals left to move by
/// hand. `tool/plans/texts/<feature>.yaml` answers what the texts alone do not.
///
/// Run in client/: `fvm dart run tool/l10n/move_texts.dart <feature>...`, where
/// `core` stands for everything outside `lib/src/features/`. `--search-labels`
/// moves only the labels of `@Queryable` and `@QueryableField`.
Future<void> main(List<String> arguments) async {
  final movesOnlySearchLabels = arguments.contains(MoveTexts.searchLabelsFlag);
  for (final feature in arguments.whereNot(
    (a) => a == MoveTexts.searchLabelsFlag,
  )) {
    await MoveTexts(
      p.current,
      feature,
      movesOnlySearchLabels: movesOnlySearchLabels,
    ).run();
  }
}

class MoveTexts {
  static const searchLabelsFlag = '--search-labels';
  static const _textsLibrary =
      'package:church_admin/src/core/l10n/strings.g.dart';
  static const _generatedMarkers = [
    '/__generated__/',
    '.g.dart',
    '.freezed.dart',
  ];

  final String _root;
  final String _feature;
  final bool _movesOnlySearchLabels;

  String get _featureDirectory => _feature == 'core'
      ? p.join(_root, 'lib', 'src')
      : p.join(_root, 'lib', 'src', 'features', _feature);

  String get _textsDirectory =>
      p.join(_featureDirectory, _feature == 'core' ? 'core' : '', 'l10n');

  MoveTexts(
    this._root,
    this._feature, {
    required this._movesOnlySearchLabels,
  });

  Future<void> run() async {
    final index = TextIndex({
      for (final file in Directory(
        _textsDirectory,
      ).listSync().whereType<File>())
        if (file.path.endsWith('.i18n.yaml'))
          p.basename(file.path).split('_').first: file.readAsStringSync(),
    });
    final planFile = File(
      p.join(_root, 'tool', 'plans', 'texts', '$_feature.yaml'),
    );
    final plan = planFile.existsSync()
        ? TextPlan.parse(planFile.readAsStringSync())
        : const TextPlan.empty();
    final session = AnalysisContextCollection(
      includedPaths: [p.join(_root, 'lib')],
    ).contexts.single.currentSession;

    final files = _handWrittenFilesIn(_featureDirectory);
    final labels = await _enumLabels(session, index, files);
    final sources = <String, String>{};
    final readers = <String>{};
    int left = 0;
    for (final path in _handWrittenFilesIn(p.join(_root, 'lib'))) {
      final isOfFeature = files.contains(path);
      final content = File(path).readAsStringSync();
      final mayHoldTexts =
          isOfFeature && ArabicLiteral.arabicScript.hasMatch(content);
      if (!mayHoldTexts && !labels.mentionsAny(content)) continue;

      final unit = await session.getResolvedUnit(path);
      if (unit is! ResolvedUnitResult) continue;

      final move = UnitTextMove(
        unit,
        index,
        plan,
        labels,
        pathInFeature: p.relative(path, from: _featureDirectory),
        movesOnlyQueryableLabels: _movesOnlySearchLabels,
      );
      final source = isOfFeature ? move.run() : move.runForLabelsOnly();
      if (source != null) {
        sources[path] = source;
        readers.add(unit.libraryElement.firstFragment.source.fullName);
      }
      if (move.left.isEmpty) continue;
      stdout.writeln(p.relative(path, from: _root));
      for (final line in move.left) {
        stdout.writeln('  $line');
      }
      left += move.left.length;
    }

    for (final path in readers) {
      final unit = session.getParsedUnit(path);
      if (unit is! ParsedUnitResult) continue;
      sources[path] = _withTextsImport(
        sources[path] ?? unit.content,
        unit.unit.directives.whereType<NamespaceDirective>().toList(),
      );
    }
    sources.forEach((path, source) => File(path).writeAsStringSync(source));
    if (sources.isNotEmpty) {
      Process.runSync(Platform.resolvedExecutable, ['format', ...sources.keys]);
    }
    for (final (:enumName, :field) in labels.fieldsKeptAsGetters) {
      stdout.writeln(
        '$enumName.$field stays a getter: not only widgets read it',
      );
    }
    stdout.writeln(
      '$_feature: ${sources.length} files rewritten, $left literals left.',
    );
  }

  // Edits never touch the directives, so their offsets still fit [source].
  String _withTextsImport(
    String source,
    List<NamespaceDirective> directives,
  ) {
    final hasImport = directives.any(
      (directive) => directive.uri.stringValue == _textsLibrary,
    );
    if (hasImport) return source;
    if (directives.isEmpty) return "import '$_textsLibrary';\n\n$source";

    return DirectiveBlock(source, directives).rebuilt(directives, {
      (uri: _textsLibrary, isExport: false, text: "import '$_textsLibrary';"),
    });
  }

  Future<EnumLabelsReadInPresentation> _enumLabels(
    AnalysisSession session,
    TextIndex index,
    Set<String> files,
  ) async {
    final textsByField = <EnumField, EnumTexts>{};
    final overridden = <EnumField>{};
    if (!_movesOnlySearchLabels) {
      for (final path in files) {
        final unit = session.getParsedUnit(path);
        if (unit is! ParsedUnitResult) continue;
        for (final declaration
            in unit.unit.declarations.whereType<EnumDeclaration>()) {
          final move = EnumLabelMove(
            declaration,
            index,
            SourceEdits(),
            unit.content,
          );
          textsByField.addAll(move.textsByField);
          overridden.addAll(move.overriddenFields);
        }
      }
    }
    final labels = EnumLabelsReadInPresentation(
      textsByField,
      overridden: overridden,
    );
    for (final path in _handWrittenFilesIn(p.join(_root, 'lib'))) {
      if (!labels.mentionsAny(File(path).readAsStringSync())) continue;
      final unit = await session.getResolvedUnit(path);
      if (unit is ResolvedUnitResult) labels.addReadsOf(unit.unit, path: path);
    }

    return labels;
  }

  Set<String> _handWrittenFilesIn(String directory) => {
    for (final file in Directory(
      directory,
    ).listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart') &&
          !_generatedMarkers.any(file.path.contains) &&
          (_feature != 'core' ||
              directory != _featureDirectory ||
              !p.isWithin(p.join(_featureDirectory, 'features'), file.path)))
        file.path,
  }.sorted().toSet();
}
