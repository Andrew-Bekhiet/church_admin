import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/color_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/gender_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender_is_male_converter.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'meeting.freezed.dart';
part 'meeting.g.dart';

@freezed
@JsonSerializable()
@Queryable()
class Meeting extends ViewableWithID
    with _$Meeting
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField()
  final String name;

  @JsonKey(defaultValue: MeetingAudience.personsAndServants)
  @QueryableField(label: 'audience')
  final MeetingAudience audience;

  @JsonKey(defaultValue: false)
  @QueryableField(label: 'isArchived')
  final bool isArchived;

  @JsonKey(defaultValue: true)
  @QueryableField(label: 'showKodasCheckbox')
  final bool showKodasCheckbox;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField()
  final Color? color;

  final String? serviceId;

  @QueryableField()
  final Service? service;

  @QueryableField(label: 'serviceStudyYear')
  final int? serviceStudyYear;

  @QueryableField()
  final StudyYear? studyYear;

  @GenderIsMaleConverter()
  @QueryableField()
  final Gender serviceGender;

  final String? groupId;

  @QueryableField()
  final Group? group;

  final int? autoAttendanceWeekday;

  bool get hasAutoAttendanceSchedule => autoAttendanceWeekday != null;

  WholeScope get wholeScope {
    final isOfService = group == null && groupId == null;

    return isOfService ? WholeScope.service : WholeScope.group;
  }

  @override
  String get typeName => AdvancedQueriesMetadata().meeting.name;

  const Meeting({
    required this.id,
    required this.name,
    required this.audience,
    required this.isArchived,
    this.showKodasCheckbox = true,
    this.serviceGender = Gender.any,
    this.color,
    this.serviceId,
    this.service,
    this.serviceStudyYear,
    this.studyYear,
    this.groupId,
    this.group,
    this.autoAttendanceWeekday,
  });

  factory Meeting.fromJson(Map<String, Object?> json) =>
      _$MeetingFromJson(json);

  @override
  Json toJson() => _$MeetingToJson(this);

  Input_HistoryMeetingsInsertInput toInsertInput() {
    return Input_HistoryMeetingsInsertInput(
      name: name,
      audience: audience.name,
      color: colorToInt(color),
      isArchived: isArchived,
      showKodasCheckbox: showKodasCheckbox,
      serviceId: service?.id.toUuid() ?? serviceId?.toUuid(),
      serviceStudyYear: serviceStudyYear,
      serviceGender: serviceGender.isMale,
      groupId: group?.id.toUuid() ?? groupId?.toUuid(),
    );
  }

  Input_HistoryMeetingsSetInput toUpdateInput({required Meeting oldMeeting}) {
    Input_HistoryMeetingsSetInput result = Input_HistoryMeetingsSetInput();
    if (name != oldMeeting.name) {
      result = result.copyWith(name: name);
    }
    if (audience != oldMeeting.audience) {
      result = result.copyWith(audience: audience.name);
    }
    if (color != oldMeeting.color) {
      result = result.copyWith(color: colorToInt(color));
    }
    if (isArchived != oldMeeting.isArchived) {
      result = result.copyWith(isArchived: isArchived);
    }
    if (showKodasCheckbox != oldMeeting.showKodasCheckbox) {
      result = result.copyWith(showKodasCheckbox: showKodasCheckbox);
    }

    return result;
  }
}
