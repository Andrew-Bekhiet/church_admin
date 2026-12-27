import 'reported_diagnostic.dart';

class ExpectedDiagnostic {
  static final _marker = RegExp(r'//\s*expect_lint:\s*(.+)$');
  static final _item = RegExp(r'([a-z_]+)(?:\(([^)]*)\))?');

  static Iterable<ExpectedDiagnostic> parse(
    String path,
    List<String> lines,
  ) sync* {
    for (final (index, text) in lines.indexed) {
      final marker = _marker.firstMatch(text);
      if (marker == null) continue;

      for (final item in _item.allMatches(marker.group(1) ?? '')) {
        yield ExpectedDiagnostic(
          ruleName: item.group(1) ?? '',
          path: path,
          line: index + 2,
          messagePart: item.group(2),
        );
      }
    }
  }

  final String ruleName;
  final String path;
  final int line;
  final String? messagePart;

  const ExpectedDiagnostic({
    required this.ruleName,
    required this.path,
    required this.line,
    required this.messagePart,
  });

  bool isMetBy(ReportedDiagnostic reported) =>
      reported.ruleName == ruleName &&
      reported.path == path &&
      reported.line == line &&
      (messagePart == null || reported.message.contains(messagePart ?? ''));

  @override
  String toString() =>
      '$path:$line $ruleName${messagePart == null ? '' : ' ($messagePart)'}';
}
