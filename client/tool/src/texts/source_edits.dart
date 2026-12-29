import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';

typedef _Edit = ({int offset, int end, String text});

/// Replacements in one source, applied from its end to its start.
class SourceEdits {
  final Map<(int, int), _Edit> _edits = {};

  bool get isEmpty => _edits.isEmpty;

  void replace(int offset, int end, String text) =>
      _edits[(offset, end)] = (offset: offset, end: end, text: text);

  void replaceNode(AstNode node, String text) =>
      replace(node.offset, node.end, text);

  void insert(int offset, String text) => _edits.update(
    (offset, offset),
    (edit) => (offset: offset, end: offset, text: edit.text + text),
    ifAbsent: () => (offset: offset, end: offset, text: text),
  );

  String appliedTo(String source) {
    String edited = source;
    int lastOffset = source.length + 1;
    for (final edit in _edits.values.sorted(
      (a, b) => b.offset != a.offset
          ? b.offset.compareTo(a.offset)
          : b.end.compareTo(a.end),
    )) {
      if (edit.end > lastOffset) {
        throw StateError('Two edits meet at ${edit.offset}');
      }
      edited = edited.replaceRange(edit.offset, edit.end, edit.text);
      lastOffset = edit.offset;
    }

    return edited;
  }
}
