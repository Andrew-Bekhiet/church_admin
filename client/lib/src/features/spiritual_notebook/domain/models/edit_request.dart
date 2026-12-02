import 'package:equatable/equatable.dart';

class EditRequest extends Equatable {
  final String id;
  final String personRef;
  final String displayName;
  final String state;
  final Map<String, dynamic> changes;
  final Map<String, dynamic> current;
  final String? note;
  final String? appliedIn;
  final String? reason;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    personRef,
    displayName,
    state,
    changes,
    current,
    note,
    appliedIn,
    reason,
    createdAt,
  ];

  const EditRequest({
    required this.id,
    required this.personRef,
    required this.displayName,
    required this.state,
    required this.changes,
    required this.current,
    this.note,
    this.appliedIn,
    this.reason,
    this.createdAt,
  });

  factory EditRequest.fromJson(Map<String, dynamic> json) {
    final rawChanges = json['changes'];
    final rawCurrent = json['current'];
    final rawCreatedAt = json['created_at']?.toString();

    return EditRequest(
      id: json['id']?.toString() ?? '',
      personRef: json['person_ref']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      state: json['state']?.toString() ?? 'pending',
      changes: rawChanges is Map<String, dynamic> ? rawChanges : const {},
      current: rawCurrent is Map<String, dynamic> ? rawCurrent : const {},
      note: json['note']?.toString(),
      appliedIn: json['applied_in']?.toString(),
      reason: json['reason']?.toString(),
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }
}
