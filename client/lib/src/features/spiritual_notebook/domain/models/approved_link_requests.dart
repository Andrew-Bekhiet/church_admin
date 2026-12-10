import 'package:church_admin/church_admin.dart';
import 'package:json_annotation/json_annotation.dart';

part 'approved_link_requests.g.dart';

/// The Core's answer to approving all of a class's link requests.
@JsonSerializable(createToJson: false)
class ApprovedLinkRequests {
  /// How many it approved; none when it does not say.
  @JsonKey(name: 'approved', defaultValue: 0)
  final int count;

  const ApprovedLinkRequests({required this.count});

  factory ApprovedLinkRequests.fromJson(Json json) =>
      _$ApprovedLinkRequestsFromJson(json);
}
