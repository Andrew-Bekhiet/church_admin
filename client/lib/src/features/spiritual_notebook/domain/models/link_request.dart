import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class LinkRequest extends Equatable {
  final String id;
  final LinkRequestState state;
  final LinkRequestTier tier;
  final bool twin;
  final LinkRequestSource source;
  final String typedName;
  final String? typedBirthDate;
  final List<LinkRequestCandidate> held;
  final LinkRequestWritten? written;
  final DateTime? createdAt;

  bool get isProvisional => state == LinkRequestState.provisional;

  /// Approve-all confirms exactly these (church-admin.md §A9).
  bool get isApprovedByApproveAll =>
      isProvisional && tier == LinkRequestTier.high;

  /// The people the servant can pick from; a row without a `person_ref`
  /// cannot be linked.
  List<LinkRequestCandidate> get selectableCandidates =>
      held.where((c) => c.personRef != null).toList();

  bool get needsCandidateSelection => selectableCandidates.length > 1;

  /// The phone match of the only suggested person, if any.
  PhoneMatch? get phoneMatches =>
      held.length == 1 ? held.firstOrNull?.phoneMatches : null;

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
    written,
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
    this.written,
    this.createdAt,
  });

  factory LinkRequest.fromJson(Map<String, dynamic> json) {
    final rawTyped = json['typed'];
    final typed = rawTyped is Map<String, dynamic> ? rawTyped : const {};
    final rawHeld = json['held'];
    final rawWritten = json['written'];
    final rawCreatedAt = json['created_at']?.toString();

    return LinkRequest(
      id: json['id']?.toString() ?? '',
      state: LinkRequestState.fromWire(json['state']?.toString()),
      tier: LinkRequestTier.fromWire(json['tier']?.toString()),
      twin: json['twin'] == true,
      source: LinkRequestSource.fromWire(json['source']?.toString()),
      typedName: typed['name']?.toString() ?? '',
      typedBirthDate: typed['birth_date']?.toString(),
      held: rawHeld is List
          ? rawHeld
                .whereType<Map<String, dynamic>>()
                .map(LinkRequestCandidate.fromJson)
                .toList()
          : const [],
      written: rawWritten is Map<String, dynamic>
          ? LinkRequestWritten.fromJson(rawWritten)
          : null,
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }
}
