import 'package:equatable/equatable.dart';

class EncouragementResult extends Equatable {
  final List<String> sent;
  final Map<String, String> skippedReasons;

  @override
  List<Object?> get props => [sent, skippedReasons];

  const EncouragementResult({
    required this.sent,
    required this.skippedReasons,
  });

  factory EncouragementResult.fromJson(Map<String, dynamic> json) {
    final rawSent = json['sent'];
    final rawSkipped = json['skipped'];
    final skippedMap = <String, String>{};
    if (rawSkipped is List) {
      for (final entry in rawSkipped.whereType<Map<String, dynamic>>()) {
        final ref = entry['person_ref']?.toString();
        final reason = entry['reason']?.toString();
        if (ref != null && reason != null) {
          skippedMap[ref] = reason;
        }
      }
    }

    return EncouragementResult(
      sent: rawSent is List
          ? rawSent.map((e) => e.toString()).toList()
          : const [],
      skippedReasons: skippedMap,
    );
  }
}
