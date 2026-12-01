import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class LinkRequest extends Equatable {
  final String id;
  final String state;
  final String tier;
  final bool twin;
  final String source;
  final String typedName;
  final String? typedBirthDate;
  final List<LinkRequestCandidate> held;
  final DateTime? createdAt;

  bool get isProvisional => state == 'provisional';

  bool get needsCandidateSelection => held.length > 1;

  @override
  List<Object?> get props => [
    id,
    state,
    tier,
    twin,
    source,
    typedName,
    typedBirthDate,
    held,
    createdAt,
  ];

  const LinkRequest({
    required this.id,
    required this.state,
    required this.tier,
    required this.twin,
    required this.source,
    required this.typedName,
    required this.held,
    this.typedBirthDate,
    this.createdAt,
  });

  factory LinkRequest.fromJson(Map<String, dynamic> json) {
    final rawTyped = json['typed'];
    final rawHeld = json['held'];
    final rawCreatedAt = json['created_at']?.toString();

    return LinkRequest(
      id: json['id']?.toString() ?? '',
      state: json['state']?.toString() ?? 'pending',
      tier: json['tier']?.toString() ?? 'medium',
      twin: json['twin'] == true,
      source: json['source']?.toString() ?? 'join',
      typedName: rawTyped is Map<String, dynamic>
          ? rawTyped['name']?.toString() ?? ''
          : '',
      typedBirthDate: rawTyped is Map<String, dynamic>
          ? rawTyped['birth_date']?.toString()
          : null,
      held: rawHeld is List
          ? rawHeld
                .whereType<Map<String, dynamic>>()
                .map(LinkRequestCandidate.fromJson)
                .toList()
          : const [],
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }
}
