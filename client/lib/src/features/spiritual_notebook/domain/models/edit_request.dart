import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class EditRequest extends Equatable {
  /// `applied_in` of a Church Admin person's request (church-admin.md §A10).
  static const String _appliedInChurchAdmin = 'church_admin';

  static Map<EditRequestField, Object?> _fieldsOf(Object? raw) => {
    if (raw is Map<String, dynamic>)
      for (final MapEntry(:key, :value) in raw.entries)
        if (EditRequestField.fromWire(key) case final field?) field: value,
  };

  final String id;
  final String personRef;
  final String displayName;
  final String state;

  /// Only the fields asked for; a null value clears the field.
  final Map<EditRequestField, Object?> changes;

  /// What the Core held when asked. Numbers that came from Church Admin are
  /// always null here (church-admin.md §A10).
  final Map<EditRequestField, Object?> current;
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

  /// Approved for a Church Admin person: the Core leaves the record to
  /// Church Admin's backend, which applies the change a little later.
  bool get waitsForChurchAdmin => appliedIn == _appliedInChurchAdmin;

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
    final rawCreatedAt = json['created_at']?.toString();

    return EditRequest(
      id: json['id']?.toString() ?? '',
      personRef: json['person_ref']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      state: json['state']?.toString() ?? 'pending',
      changes: _fieldsOf(json['changes']),
      current: _fieldsOf(json['current']),
      note: json['note']?.toString(),
      appliedIn: json['applied_in']?.toString(),
      reason: json['reason']?.toString(),
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }
}
