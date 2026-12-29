import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';

typedef DirectiveLine = ({String uri, bool isExport, String text});

class DirectiveBlock {
  static const int _relativeImportSection = 2;
  static const int _importSectionCount = 3;

  static int _sectionOf(DirectiveLine line) =>
      (line.isExport ? _importSectionCount : 0) +
      switch (line.uri) {
        final uri when uri.startsWith('dart:') => 0,
        final uri when uri.startsWith('package:') => 1,
        _ => _relativeImportSection,
      };

  final String _source;
  final List<NamespaceDirective> _directives;

  DirectiveBlock(this._source, this._directives);

  String rebuilt(List<NamespaceDirective> kept, Set<DirectiveLine> added) {
    final newline = _source.contains('\r\n') ? '\r\n' : '\n';
    final keptTexts = {
      for (final directive in kept)
        _source.substring(directive.offset, directive.end),
    };
    final lines = [
      for (final directive in kept)
        (
          uri: directive.uri.stringValue ?? '',
          isExport: directive is ExportDirective,
          text: _chunkOf(directive),
        ),
      ...added.where((line) => !keptTexts.contains(line.text)),
    ];
    final sections = lines.groupListsBy(_sectionOf);
    final block = [
      for (final MapEntry(value: sectionLines) in sections.entries.sortedBy(
        (entry) => entry.key,
      ))
        sectionLines
            .sortedBy((line) => line.uri)
            .map((line) => line.text)
            .join(newline),
    ].join('$newline$newline');

    return _source.replaceRange(
      _directives.first.offset,
      _directives.last.end,
      block,
    );
  }

  String _chunkOf(NamespaceDirective directive) {
    final index = _directives.indexOf(directive);
    final start = index == 0
        ? directive.offset
        : _source.indexOf('\n', _directives[index - 1].end) + 1;

    return _source.substring(start, directive.end).trim();
  }
}
