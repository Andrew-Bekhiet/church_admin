import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class CoreCohort extends Equatable {
  /// What the sync puts before a class's, a service's and a group's id in
  /// its cohort's [ref].
  static const String classRefPrefix = 'cls:';
  static const String serviceRefPrefix = 'svc:';
  static const String groupRefPrefix = 'grp:';

  final String id;
  final String ref;
  final String name;
  final CoreCohortKind kind;
  final String? parentRef;
  final int? studyYear;
  final bool deleted;
  final DateTime? updatedAt;

  bool get isServantsCohort => kind == CoreCohortKind.servants;

  @override
  List<Object?> get props => [
    id,
    ref,
    name,
    kind,
    parentRef,
    studyYear,
    deleted,
    updatedAt,
  ];

  const CoreCohort({
    required this.id,
    required this.ref,
    required this.name,
    required this.kind,
    required this.deleted,
    this.parentRef,
    this.studyYear,
    this.updatedAt,
  });

  factory CoreCohort.fromJson(Map<String, dynamic> json) {
    final rawUpdatedAt = json['updated_at']?.toString();

    return CoreCohort(
      id: json['id']?.toString() ?? '',
      ref: json['ref']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      kind: CoreCohortKind.fromWire(json['kind']?.toString()),
      parentRef: json['parent_ref']?.toString(),
      studyYear: (json['study_year'] as num?)?.toInt(),
      deleted: json['deleted'] == true,
      updatedAt: rawUpdatedAt != null ? DateTime.tryParse(rawUpdatedAt) : null,
    );
  }
}
