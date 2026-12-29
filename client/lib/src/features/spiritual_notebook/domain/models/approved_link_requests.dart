import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:json_annotation/json_annotation.dart';

part 'approved_link_requests.g.dart';

/// The Core's answer to approving all of a class's link requests.
@coreFromJson
class ApprovedLinkRequests {
  /// How many it approved; none when it does not say.
  @JsonKey(name: 'approved', defaultValue: 0)
  final int count;

  const ApprovedLinkRequests({required this.count});

  factory ApprovedLinkRequests.fromJson(Json json) =>
      _$ApprovedLinkRequestsFromJson(json);
}
