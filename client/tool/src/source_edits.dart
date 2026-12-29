import 'package:collection/collection.dart';

typedef SourceEdit = ({int offset, int end, String text});

class SourceEdits {
  final String source;
  final List<SourceEdit> _edits = [];

  SourceEdits(this.source);

  void replace(int offset, int end, String text) =>
      _edits.add((offset: offset, end: end, text: text));

  void insert(int offset, String text) => replace(offset, offset, text);

  String renderAndConsume(int offset, int end) {
    final inside = _edits
        .where((edit) => edit.offset >= offset && edit.end <= end)
        .toList();
    _edits.removeWhere(inside.contains);

    return _applied(source.substring(offset, end), inside, offset);
  }

  String applied() => _applied(source, _edits, 0);

  String _applied(String text, List<SourceEdit> edits, int base) {
    final ordered = edits.sorted((a, b) {
      final byOffset = b.offset.compareTo(a.offset);

      return byOffset == 0 ? b.end.compareTo(a.end) : byOffset;
    });
    String result = text;
    int limit = text.length;
    for (final edit in ordered) {
      final start = edit.offset - base;
      final end = edit.end - base;
      if (end > limit) {
        throw StateError('Overlapping edits at ${edit.offset}: $edits');
      }
      result = result.replaceRange(start, end, edit.text);
      limit = start;
    }

    return result;
  }
}
