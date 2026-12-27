import 'package:church_admin/church_admin.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'meeting.freezed.dart';
part 'meeting.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'اجتماع')
class Meeting extends ViewableWithID
    with _$Meeting
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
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
  @QueryableField(label: 'اللون')
  final Color? color;

  final String? serviceId;

  @QueryableField(label: 'الخدمة')
  final Service? service;

  @QueryableField(label: 'serviceStudyYear')
  final int? serviceStudyYear;

  @QueryableField(label: 'السنة الدراسية')
  final StudyYear? studyYear;

  @GenderIsMaleConverter()
  @QueryableField(label: 'نوع المخدومين المسؤول عنهم')
  final Gender serviceGender;

  final String? groupId;

  @QueryableField(label: 'المجموعة')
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
