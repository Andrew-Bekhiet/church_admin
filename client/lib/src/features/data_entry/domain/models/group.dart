import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/graphql/scalars/date_range.dart';
import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/color_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_range_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_time_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'group.freezed.dart';
part 'group.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'المجموعات')
class Group extends ViewableWithIDAndImage
    with _$Group
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField(label: 'اللون')
  final Color? color;

  @LocalDateTimeConverter()
  @QueryableField(label: 'أخر تحديث للصورة')
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  final String? serviceId;

  @QueryableField(label: 'الخدمة')
  final Service? service;

  @QueryableField(label: 'الاجتماع الافتراضي')
  final Meeting? defaultMeeting;

  @QueryableField(label: 'meetings')
  final List<Meeting>? meetings;

  @JsonKey(fromJson: dateRangeFromString, toJson: dateRangeToString)
  @QueryableField(label: 'validity', codeOnly: true)
  final DateTimeRange? validity;

  @QueryableField(label: 'أخر تحديث البيانات')
  final LastRecordedByInfo? lastEdit;

  @JsonKey(fromJson: adminUsersFromJson, toJson: adminUsersToJson)
  @QueryableField.manyToMany(through: AdminOnData)
  final List<User>? adminUsers;

  @JsonKey(includeToJson: false)
  final bool userCanEdit;

  @override
  ObjectImageInfo get imageInfo =>
      FunctionsObjectImageInfo('groups', id, lastUpdatedTime: photoUpdatedAt);

  @override
  String get typeName => AdvancedQueriesMetadata().group.name;

  const Group({
    required this.id,
    required this.name,
    this.userCanEdit = false,
    this.color,
    this.photoUpdatedAt,
    this.blurhash,
    this.serviceId,
    this.service,
    this.defaultMeeting,
    this.validity,
    this.meetings,
    this.lastEdit,
    this.adminUsers,
  });

  factory Group.fromJson(Map<String, Object?> json) => _$GroupFromJson(json);

  @override
  Json toJson() => _$GroupToJson(this);

  Input_GroupsInsertInput toInsertInput() {
    return Input_GroupsInsertInput(
      name: name,
      color: colorToInt(color),
      serviceId: service?.id.toUuid() ?? serviceId?.toUuid(),
      defaultMeetingId: defaultMeeting?.id.toUuid(),
      validity: validity,
    );
  }

  Input_GroupsSetInput toUpdateInput({
    required Group oldObject,
  }) {
    Input_GroupsSetInput result = Input_GroupsSetInput();

    if (name != oldObject.name) {
      result = result.copyWith(name: name);
    }

    if (color != oldObject.color) {
      result = result.copyWith(color: colorToInt(color));
    }

    if (service?.id != oldObject.service?.id) {
      result = result.copyWith(serviceId: service?.id.toUuid());
    }

    if (defaultMeeting?.id != oldObject.defaultMeeting?.id) {
      result = result.copyWith(defaultMeetingId: defaultMeeting?.id.toUuid());
    }

    if (validity != oldObject.validity) {
      result = result.copyWith(validity: validity);
    }

    return result;
  }
}
