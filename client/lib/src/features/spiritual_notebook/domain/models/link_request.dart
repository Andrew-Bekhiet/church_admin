import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_candidate.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_tier.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_written.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/phone_match.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'link_request.freezed.dart';
part 'link_request.g.dart';

@coreModel
@coreFromJson
class LinkRequest with _$LinkRequest {
  static Object? _inTyped(Map<dynamic, dynamic> json, String key) =>
      CoreJson.object(json, 'typed')[key];

  @JsonKey(defaultValue: '')
  final String id;

  /// A state this version does not know is pending.
  @JsonKey(
    defaultValue: LinkRequestState.pending,
    unknownEnumValue: LinkRequestState.pending,
  )
  final LinkRequestState state;

  /// A tier this version does not know is weak.
  @JsonKey(
    defaultValue: LinkRequestTier.weak,
    unknownEnumValue: LinkRequestTier.weak,
  )
  final LinkRequestTier tier;

  @JsonKey(defaultValue: false)
  final bool twin;

  /// A source this version does not know is a join.
  @JsonKey(
    defaultValue: LinkRequestSource.join,
    unknownEnumValue: LinkRequestSource.join,
  )
  final LinkRequestSource source;

  @JsonKey(name: 'name', readValue: _inTyped, defaultValue: '')
  final String typedName;

  @JsonKey(name: 'birth_date', readValue: _inTyped)
  final String? typedBirthDate;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <LinkRequestCandidate>[])
  final List<LinkRequestCandidate> held;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final LinkRequestWritten? written;

  @JsonKey(fromJson: CoreJson.time)
  final DateTime? createdAt;

  bool get isProvisional => state == LinkRequestState.provisional;

  /// Approve-all confirms exactly these.
  bool get isApprovedByApproveAll =>
      isProvisional && tier == LinkRequestTier.high;

  /// A person who joined from the class link: he is in the class already, and
  /// stays listed until the servant keeps him (approve) or takes him out
  /// (reject).
  bool get joinedByLink =>
      source == LinkRequestSource.written && state == LinkRequestState.approved;

  /// For a join from the class link: he continued a person Church Admin holds
  /// in the class, rather than a new profile the Core made for him.
  bool get joinedAsChurchAdminPerson =>
      held.any((person) => person.isChurchAdminPerson);

  /// The people the servant can pick from; a row without a `person_ref`
  /// cannot be linked.
  List<LinkRequestCandidate> get selectableCandidates =>
      held.where((c) => c.personRef != null).toList();

  bool get needsCandidateSelection => selectableCandidates.length > 1;

  /// A pending request links him to a person Church Admin holds; with no one to
  /// pick, the Core refuses to approve it.
  bool get canBeApproved =>
      state != LinkRequestState.pending || selectableCandidates.isNotEmpty;

  /// The phone match of the only suggested person, if any.
  PhoneMatch? get phoneMatches =>
      held.length == 1 ? held.firstOrNull?.phoneMatches : null;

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

  factory LinkRequest.fromJson(Json json) => _$LinkRequestFromJson(json);
}
