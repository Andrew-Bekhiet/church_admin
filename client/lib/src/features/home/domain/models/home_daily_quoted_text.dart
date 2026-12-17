import 'package:equatable/equatable.dart';

class HomeDailyQuotedText extends Equatable {
  static final RegExp _whitespace = RegExp(r'\s+');

  final String text;
  final String? reference;

  /// The text, then its reference, on one line.
  String get preview =>
      [text, ?reference].join(' ').replaceAll(_whitespace, ' ');

  @override
  List<Object?> get props => [text, reference];

  const HomeDailyQuotedText({required this.text, this.reference});

  factory HomeDailyQuotedText.parse(String rawText) {
    final lines = rawText.trim().split('\n');
    final lastLine = lines.last.trim();
    final lastLineIsReference =
        lines.length > 1 && lastLine.startsWith('(') && lastLine.endsWith(')');

    if (!lastLineIsReference) {
      return HomeDailyQuotedText(text: rawText.trim());
    }

    return HomeDailyQuotedText(
      text: lines.take(lines.length - 1).join('\n').trim(),
      reference: lastLine,
    );
  }
}
