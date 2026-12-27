class ReportedDiagnostic {
  static ReportedDiagnostic? fromMachineLine(String line) {
    final fields = line.split(RegExp(r'(?<!\\)\|'));
    if (fields.length < 8) return null;
    final lineNumber = int.tryParse(fields[4]);
    if (lineNumber == null) return null;

    return ReportedDiagnostic(
      ruleName: fields[2].toLowerCase(),
      path: fields[3],
      line: lineNumber,
      column: int.tryParse(fields[5]) ?? 0,
      message: fields.sublist(7).join('|').replaceAll(r'\|', '|'),
    );
  }

  final String ruleName;
  final String path;
  final int line;
  final int column;
  final String message;

  @override
  int get hashCode => Object.hash(ruleName, path, line, column, message);

  const ReportedDiagnostic({
    required this.ruleName,
    required this.path,
    required this.line,
    required this.column,
    required this.message,
  });

  @override
  bool operator ==(Object other) =>
      other is ReportedDiagnostic &&
      other.ruleName == ruleName &&
      other.path == path &&
      other.line == line &&
      other.column == column &&
      other.message == message;

  @override
  String toString() => '$path:$line $ruleName: $message';
}
