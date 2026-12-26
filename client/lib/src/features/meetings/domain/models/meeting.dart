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

  @TimeOfDayConverter()
  final TimeOfDay? autoAttendanceStartTime;

  @TimeOfDayConverter()
  final TimeOfDay? autoAttendanceEndTime;

  @TimeOfDayConverter()
  final TimeOfDay? autoCommunionStartTime;

  @TimeOfDayConverter()
  final TimeOfDay? autoCommunionEndTime;

  @JsonKey(defaultValue: false)
  final bool autoAttendanceRecordsServants;

  bool get hasAutoAttendanceSchedule => autoAttendanceSchedule != null;

  AutoAttendanceSchedule? get autoAttendanceSchedule => switch (this) {
    Meeting(
      autoAttendanceWeekday: final weekday?,
      autoAttendanceStartTime: final attendanceStart?,
      autoAttendanceEndTime: final attendanceEnd?,
    ) =>
      AutoAttendanceSchedule(
        weekday: weekday,
        attendanceWindow: PunchWindow(
          start: attendanceStart,
          end: attendanceEnd,
        ),
        communionWindow: switch ((
          autoCommunionStartTime,
          autoCommunionEndTime,
        )) {
          (final start?, final end?) => PunchWindow(start: start, end: end),
          _ => null,
        },
        recordsServants: autoAttendanceRecordsServants,
      ),
    _ => null,
  };

  bool get isOfGroup => groupId != null;

  ViewableWithID? get owner => service ?? group;

  String? get defaultMeetingIdOfOwner =>
      service?.defaultMeetingId ?? group?.defaultMeetingId;

  bool get isDefault => defaultMeetingIdOfOwner == id;

  String get whoAttends => [
    audience.label,
    ?studyYear?.name,
    if (serviceGender != Gender.any) serviceGender.groupLabel,
  ].join(' • ');

  @override
  String get typeName => AdvancedQueriesMetadata().meeting.name;

  const Meeting({
    required this.id,
    required this.name,
    required this.audience,
    required this.isArchived,
    this.showKodasCheckbox = true,
    this.serviceGender = Gender.any,
    this.autoAttendanceRecordsServants = false,
    this.color,
    this.serviceId,
    this.service,
    this.serviceStudyYear,
    this.studyYear,
    this.groupId,
    this.group,
    this.autoAttendanceWeekday,
    this.autoAttendanceStartTime,
    this.autoAttendanceEndTime,
    this.autoCommunionStartTime,
    this.autoCommunionEndTime,
  });

  factory Meeting.fromJson(Map<String, Object?> json) =>
      _$MeetingFromJson(json);

  @override
  Json toJson() => _$MeetingToJson(this);

  Meeting withAutoAttendanceSchedule(AutoAttendanceSchedule? schedule) =>
      copyWith(
        autoAttendanceWeekday: schedule?.weekday,
        autoAttendanceStartTime: schedule?.attendanceWindow.start,
        autoAttendanceEndTime: schedule?.attendanceWindow.end,
        autoCommunionStartTime: schedule?.communionWindow?.start,
        autoCommunionEndTime: schedule?.communionWindow?.end,
        autoAttendanceRecordsServants: schedule?.recordsServants ?? false,
      );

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
      autoAttendanceWeekday: autoAttendanceWeekday,
      autoAttendanceStartTime: autoAttendanceStartTime,
      autoAttendanceEndTime: autoAttendanceEndTime,
      autoCommunionStartTime: autoCommunionStartTime,
      autoCommunionEndTime: autoCommunionEndTime,
      autoAttendanceRecordsServants: autoAttendanceRecordsServants,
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
    if (autoAttendanceSchedule != oldMeeting.autoAttendanceSchedule) {
      result = result.copyWith(
        autoAttendanceWeekday: autoAttendanceWeekday,
        autoAttendanceStartTime: autoAttendanceStartTime,
        autoAttendanceEndTime: autoAttendanceEndTime,
        autoCommunionStartTime: autoCommunionStartTime,
        autoCommunionEndTime: autoCommunionEndTime,
        autoAttendanceRecordsServants: autoAttendanceRecordsServants,
      );
    }

    return result;
  }
}
