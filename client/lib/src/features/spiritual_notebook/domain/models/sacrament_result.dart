import 'package:equatable/equatable.dart';

class SacramentResult extends Equatable {
  final String kind;
  final String date;
  final String source;
  final String? lastConfession;
  final String? lastCommunion;

  @override
  List<Object?> get props => [
    kind,
    date,
    source,
    lastConfession,
    lastCommunion,
  ];

  const SacramentResult({
    required this.kind,
    required this.date,
    required this.source,
    this.lastConfession,
    this.lastCommunion,
  });

  factory SacramentResult.fromJson(Map<String, dynamic> json) =>
      SacramentResult(
        kind: json['kind']?.toString() ?? '',
        date: json['date']?.toString() ?? '',
        source: json['source']?.toString() ?? 'self',
        lastConfession: json['last_confession']?.toString(),
        lastCommunion: json['last_communion']?.toString(),
      );
}
